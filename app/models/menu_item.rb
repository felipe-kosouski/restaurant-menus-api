class MenuItem < ApplicationRecord
  has_many :menu_entries, dependent: :destroy
  has_many :menus, through: :menu_entries

  validates :name, presence: true
  validates :price, presence: true, numericality: { greater_than: 0 }
end
