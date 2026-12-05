class AvailabilitiesController < ApplicationController
  PAGE_LIMIT = 24

  before_action :authenticate, only: %i[index show edit update destroy]
  before_action :set_availability, only: %i[edit update destroy]
  verify_authorized
  skip_verify_authorized only: %i[index]
  verify_authorized_scoped only: %i[index]

  def index
    relation = authorized_scope(Availability.all, type: :active_record_relation, as: :read, with: AvailabilityPolicy).soonest_first
    @pagy, @availabilities = pagy(
      :keyset, relation, limit: PAGE_LIMIT,
      pre_serialize: ->(attributes) do
        attributes["starts_at"] = attributes["starts_at"].iso8601(6)
      end
    )
    @new_availability = Availability.new
    @new_availability.player = current_account
  end

  def show
    @availability = authorized_scope(Availability.all, type: :active_record_relation, as: :read, with: AvailabilityPolicy).find(params.expect(:id))
    authorize! @availability, to: :read?, with: AvailabilityPolicy
  end

  def new
    @availability = Availability.new
    @availability.player = current_account
    authorize! @availability, to: :manage?, with: AvailabilityPolicy
  end

  def create
    @availability = Availability.new(availability_params)
    @availability.player = current_account
    authorize! @availability, to: :manage?, with: AvailabilityPolicy
    if @availability.save
      redirect_to availability_path(@availability), status: :see_other,
        success: with_bookings(t(".success"))
    else
      render :new, status: :unprocessable_content
    end
  end

  def edit
    authorize! @availability, to: :manage?, with: AvailabilityPolicy
  end

  def update
    authorize! @availability, to: :manage?, with: AvailabilityPolicy
    if @availability.update(availability_params)
      redirect_to availability_path(@availability), status: :see_other,
        success: with_bookings(t(".success"))
    else
      render :edit, status: :unprocessable_content
    end
  end

  def destroy
    authorize! @availability, to: :destroy?, with: AvailabilityPolicy
    @availability.destroy!
    redirect_to availabilities_path, status: :see_other,
      success: with_bookings(t(".success"))
  end

  private

  # Free times changed, so look for new matches in the player's current boxes (MatchMaker).
  def with_bookings(message)
    booked = MatchMaker.for_player(current_account)
    return message if booked.empty?
    [message, t("availabilities.booked", count: booked.size)].join(" ")
  end

  def set_availability
    @availability = authorized_scope(Availability.all, type: :active_record_relation, as: :manage, with: AvailabilityPolicy).find(params.expect(:id))
  end

  def availability_params
    params.expect(availability: [:starts_at, :ends_at])
  end
end
