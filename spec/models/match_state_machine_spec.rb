require "rails_helper"

RSpec.describe Match, type: :model do
  it "status begins in scheduled" do
    expect(described_class.new.status).to eq("scheduled")
  end

  it "status admits only its closed state set" do
    record = described_class.new
    record.write_attribute(:status, "outside_the_closed_state_set")
    record.validate

    expect(record.errors[:status]).not_to be_empty

    ["scheduled", "awaiting_confirmation", "played", "cancelled"].each do |state|
      in_domain = described_class.new
      in_domain.write_attribute(:status, state)
      in_domain.validate

      expect(in_domain.errors[:status]).to be_empty
    end
  end

  it "status rejects direct assignment" do
    record = described_class.new
    original = record.status

    expect do
      record.status = "awaiting_confirmation"
    end.to raise_error(AASM::NoDirectAssignmentError)
    expect(record.status).to eq(original)
  end

  it "submit_score transitions status from scheduled" do
    record = build(:match)
    record.write_attribute(:status, "scheduled")
    effect_before = Time.current

    record.save!

    expect(record.may_submit_score?).to be(true)
    record.submit_score!
    record.reload
    expect(record.status).to eq("awaiting_confirmation")
    expect(record.awaiting_confirmation?).to be(true)
    expect(record.score_entered_at).to be_between(effect_before, Time.current).inclusive
  end

  it "submit_score rejects status from awaiting_confirmation" do
    record = build(:match)
    record.write_attribute(:status, "awaiting_confirmation")
    effect_before = Time.utc(2001, 2, 3, 4, 5, 6)
    record.score_entered_at = effect_before

    record.save!

    expect(record.may_submit_score?).to be(false)
    expect { record.submit_score! }.to raise_error(AASM::InvalidTransition)
    record.reload
    expect(record.status).to eq("awaiting_confirmation")
    expect(record.score_entered_at).to eq(effect_before)
  end

  it "submit_score rejects status from played" do
    record = build(:match)
    record.write_attribute(:status, "played")
    effect_before = Time.utc(2001, 2, 3, 4, 5, 6)
    record.score_entered_at = effect_before

    record.save!

    expect(record.may_submit_score?).to be(false)
    expect { record.submit_score! }.to raise_error(AASM::InvalidTransition)
    record.reload
    expect(record.status).to eq("played")
    expect(record.score_entered_at).to eq(effect_before)
  end

  it "submit_score rejects status from cancelled" do
    record = build(:match)
    record.write_attribute(:status, "cancelled")
    effect_before = Time.utc(2001, 2, 3, 4, 5, 6)
    record.score_entered_at = effect_before

    record.save!

    expect(record.may_submit_score?).to be(false)
    expect { record.submit_score! }.to raise_error(AASM::InvalidTransition)
    record.reload
    expect(record.status).to eq("cancelled")
    expect(record.score_entered_at).to eq(effect_before)
  end

  it "confirm_score transitions status from awaiting_confirmation" do
    record = build(:match)
    record.write_attribute(:status, "awaiting_confirmation")
    effect_before = Time.current

    record.save!

    expect(record.may_confirm_score?).to be(true)
    record.confirm_score!
    record.reload
    expect(record.status).to eq("played")
    expect(record.played?).to be(true)
    expect(record.score_confirmed_at).to be_between(effect_before, Time.current).inclusive
  end

  it "confirm_score rejects status from scheduled" do
    record = build(:match)
    record.write_attribute(:status, "scheduled")
    effect_before = Time.utc(2001, 2, 3, 4, 5, 6)
    record.score_confirmed_at = effect_before

    record.save!

    expect(record.may_confirm_score?).to be(false)
    expect { record.confirm_score! }.to raise_error(AASM::InvalidTransition)
    record.reload
    expect(record.status).to eq("scheduled")
    expect(record.score_confirmed_at).to eq(effect_before)
  end

  it "confirm_score rejects status from played" do
    record = build(:match)
    record.write_attribute(:status, "played")
    effect_before = Time.utc(2001, 2, 3, 4, 5, 6)
    record.score_confirmed_at = effect_before

    record.save!

    expect(record.may_confirm_score?).to be(false)
    expect { record.confirm_score! }.to raise_error(AASM::InvalidTransition)
    record.reload
    expect(record.status).to eq("played")
    expect(record.score_confirmed_at).to eq(effect_before)
  end

  it "confirm_score rejects status from cancelled" do
    record = build(:match)
    record.write_attribute(:status, "cancelled")
    effect_before = Time.utc(2001, 2, 3, 4, 5, 6)
    record.score_confirmed_at = effect_before

    record.save!

    expect(record.may_confirm_score?).to be(false)
    expect { record.confirm_score! }.to raise_error(AASM::InvalidTransition)
    record.reload
    expect(record.status).to eq("cancelled")
    expect(record.score_confirmed_at).to eq(effect_before)
  end

  it "reject_score transitions status from awaiting_confirmation" do
    record = build(:match)
    record.write_attribute(:status, "awaiting_confirmation")
    record.score_entered_at = Time.current

    record.save!

    expect(record.may_reject_score?).to be(true)
    record.reject_score!
    record.reload
    expect(record.status).to eq("scheduled")
    expect(record.scheduled?).to be(true)
    expect(record.score_entered_at).to be_nil
  end

  it "reject_score rejects status from scheduled" do
    record = build(:match)
    record.write_attribute(:status, "scheduled")
    effect_before = Time.utc(2001, 2, 3, 4, 5, 6)
    record.score_entered_at = effect_before

    record.save!

    expect(record.may_reject_score?).to be(false)
    expect { record.reject_score! }.to raise_error(AASM::InvalidTransition)
    record.reload
    expect(record.status).to eq("scheduled")
    expect(record.score_entered_at).to eq(effect_before)
  end

  it "reject_score rejects status from played" do
    record = build(:match)
    record.write_attribute(:status, "played")
    effect_before = Time.utc(2001, 2, 3, 4, 5, 6)
    record.score_entered_at = effect_before

    record.save!

    expect(record.may_reject_score?).to be(false)
    expect { record.reject_score! }.to raise_error(AASM::InvalidTransition)
    record.reload
    expect(record.status).to eq("played")
    expect(record.score_entered_at).to eq(effect_before)
  end

  it "reject_score rejects status from cancelled" do
    record = build(:match)
    record.write_attribute(:status, "cancelled")
    effect_before = Time.utc(2001, 2, 3, 4, 5, 6)
    record.score_entered_at = effect_before

    record.save!

    expect(record.may_reject_score?).to be(false)
    expect { record.reject_score! }.to raise_error(AASM::InvalidTransition)
    record.reload
    expect(record.status).to eq("cancelled")
    expect(record.score_entered_at).to eq(effect_before)
  end

  it "cancel transitions status from scheduled" do
    record = build(:match)
    record.write_attribute(:status, "scheduled")
    record.save!

    expect(record.may_cancel?).to be(true)
    record.cancel!
    record.reload
    expect(record.status).to eq("cancelled")
    expect(record.cancelled?).to be(true)
  end

  it "cancel rejects status from awaiting_confirmation" do
    record = build(:match)
    record.write_attribute(:status, "awaiting_confirmation")
    record.save!

    expect(record.may_cancel?).to be(false)
    expect { record.cancel! }.to raise_error(AASM::InvalidTransition)
    record.reload
    expect(record.status).to eq("awaiting_confirmation")
  end

  it "cancel rejects status from played" do
    record = build(:match)
    record.write_attribute(:status, "played")
    record.save!

    expect(record.may_cancel?).to be(false)
    expect { record.cancel! }.to raise_error(AASM::InvalidTransition)
    record.reload
    expect(record.status).to eq("played")
  end

  it "cancel rejects status from cancelled" do
    record = build(:match)
    record.write_attribute(:status, "cancelled")
    record.save!

    expect(record.may_cancel?).to be(false)
    expect { record.cancel! }.to raise_error(AASM::InvalidTransition)
    record.reload
    expect(record.status).to eq("cancelled")
  end

  it "submit_score does what match.status.submit_score describes" do
    raise NotImplementedError,
      "match.status.submit_score is not written yet. Replace this example with one that checks that submit_score! does what its owner description says: Records the player who pressed it as Score entered by. Allowed only when the score is a finished match under the League's Match format: one player has won 2 games (Best of 3 games) or 3 games (Best of 5 games), and every game passes the squash scoring rule."
  end

  it "a caller fires match.status.submit_score" do
    raise NotImplementedError,
      "What fires match.status.submit_score is not written yet. No generated page, route, or action calls Match#submit_score!. Write an example that checks that what you add moves status from scheduled to awaiting_confirmation, here or in a request or system spec, then delete this placeholder."
  end
end
