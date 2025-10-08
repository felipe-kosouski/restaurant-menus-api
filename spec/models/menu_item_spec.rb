require 'rails_helper'

RSpec.describe MenuItem, type: :model do
  describe 'validations' do
    it { should validate_presence_of(:name) }
    it { should validate_presence_of(:price) }
    it { should validate_numericality_of(:price).is_greater_than(0) }
  end

  describe 'associations' do
    it { should have_many(:menu_entries).dependent(:destroy) }
    it { should have_many(:menus).through(:menu_entries) }
  end
end
