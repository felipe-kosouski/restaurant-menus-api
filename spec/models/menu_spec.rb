require 'rails_helper'

RSpec.describe Menu, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:name) }
  end

  describe 'associations' do
    it { should belong_to(:restaurant) }
    it { should have_many(:menu_entries).dependent(:destroy) }
    it { should have_many(:menu_items).through(:menu_entries) }
  end
end
