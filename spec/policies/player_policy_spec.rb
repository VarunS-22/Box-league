require "rails_helper"

RSpec.describe PlayerPolicy do
  it "allows administer only where its condition holds" do
    user = create(:player)
    record = create(:player, organiser: true)

    expect(described_class.new(record, user: user).apply(:administer?)).to be_truthy
    expect(described_class.new(nil, user: user).apply(:administer?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:administer?)).to be_falsey

    denied_record = create(:player, organiser: false)
    expect(described_class.new(denied_record, user: user).apply(:administer?)).to be_falsey
  end

  it "allows read only for the authorized account" do
    user = create(:player)
    other_user = create(:player)
    record = Player.find(user.id)

    expect(described_class.new(record, user: user).apply(:read?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:read?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:read?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:read?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:read?)).to be_falsey
  end

  it "allows read on exactly the records in the read scope" do
    user = create(:player)
    other_user = create(:player)
    allowed_player = Player.find(user.id)
    other_player = Player.find(other_user.id)

    allowed_records = lambda do |account|
      Player.all.select { |player| described_class.new(player, user: account).apply(:read?) }
    end

    expect(allowed_records.call(user)).to include(allowed_player)
    expect(allowed_records.call(user)).not_to include(other_player)
    [user, other_user, nil].each do |account|
      scope = described_class.new(user: account).apply_scope(Player.all, type: :active_record_relation, name: :read)
      expect(scope).to match_array(allowed_records.call(account))
    end
  end

  it "allows use_app only for the authorized account" do
    user = create(:player)
    other_user = create(:player)
    record = Player.find(user.id)

    expect(described_class.new(record, user: user).apply(:use_app?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:use_app?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:use_app?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:use_app?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:use_app?)).to be_falsey
  end

  it "allows update only for the authorized account" do
    user = create(:player)
    other_user = create(:player)
    record = Player.find(user.id)

    expect(described_class.new(record, user: user).apply(:update?)).to be_truthy
    expect(described_class.new(record, user: other_user).apply(:update?)).to be_falsey
    expect(described_class.new(record, user: nil).apply(:update?)).to be_falsey
    expect(described_class.new(nil, user: user).apply(:update?)).to be_falsey
    expect(described_class.new(nil, user: nil).apply(:update?)).to be_falsey
  end

  it "allows update on exactly the records in the update scope" do
    user = create(:player)
    other_user = create(:player)
    allowed_player = Player.find(user.id)
    other_player = Player.find(other_user.id)

    allowed_records = lambda do |account|
      Player.all.select { |player| described_class.new(player, user: account).apply(:update?) }
    end

    expect(allowed_records.call(user)).to include(allowed_player)
    expect(allowed_records.call(user)).not_to include(other_player)
    [user, other_user, nil].each do |account|
      scope = described_class.new(user: account).apply_scope(Player.all, type: :active_record_relation, name: :update)
      expect(scope).to match_array(allowed_records.call(account))
    end
  end
end
