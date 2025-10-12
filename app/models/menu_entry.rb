class MenuEntry < ApplicationRecord
  belongs_to :menu
  belongs_to :menu_item

  validates :price, presence: true, numericality: { greater_than: 0, only_integer: true }

  def price_in_dollars
    (price / 100.0).round(2) if price.present?
  end

  def price_in_dollars=(value)
    self.price = value.present? ? (value.to_f * 100).round : nil
  end

  def price_in_cents
    price
  end

  def price_in_cents=(value)
    self.price = value.to_i if value.present?
  end
end
