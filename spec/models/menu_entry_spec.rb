require 'rails_helper'

RSpec.describe MenuEntry, type: :model do
  describe 'associations' do
    it { should belong_to(:menu) }
    it { should belong_to(:menu_item) }
  end

  describe 'validations' do
    it { should validate_presence_of(:price) }
    it { should validate_numericality_of(:price).is_greater_than(0).only_integer }
  end

  describe '#price_in_dollars' do
    let(:menu_entry) { build(:menu_entry, price: 1500) }

    it 'converts price from cents to dollars' do
      expect(menu_entry.price_in_dollars).to eq(15.0)
    end

    it 'rounds to 2 decimal places' do
      menu_entry.price = 1234
      expect(menu_entry.price_in_dollars).to eq(12.34)
    end

    it 'handles prices with fractional cents' do
      menu_entry.price = 1999
      expect(menu_entry.price_in_dollars).to eq(19.99)
    end

    it 'returns nil when price is nil' do
      menu_entry.price = nil
      expect(menu_entry.price_in_dollars).to be_nil
    end
  end

  describe '#price_in_cents' do
    let(:menu_entry) { build(:menu_entry, price: 2500) }

    it 'returns the price value in cents' do
      expect(menu_entry.price_in_cents).to eq(2500)
    end

    it 'returns nil when price is nil' do
      menu_entry.price = nil
      expect(menu_entry.price_in_cents).to be_nil
    end
  end

  describe '#price_in_cents=' do
    let(:menu_entry) { build(:menu_entry) }

    it 'sets the price from cents value' do
      menu_entry.price_in_cents = 1500
      expect(menu_entry.price).to eq(1500)
    end

    it 'converts string to integer' do
      menu_entry.price_in_cents = '2500'
      expect(menu_entry.price).to eq(2500)
    end

    it 'handles decimal strings by converting to integer' do
      menu_entry.price_in_cents = '1999.50'
      expect(menu_entry.price).to eq(1999)
    end

    it 'does not set price when value is nil' do
      menu_entry.price = 1000
      menu_entry.price_in_cents = nil
      expect(menu_entry.price).to eq(1000)
    end

    it 'does not set price when value is empty string' do
      menu_entry.price = 1000
      menu_entry.price_in_cents = ''
      expect(menu_entry.price).to eq(1000)
    end
  end
end
