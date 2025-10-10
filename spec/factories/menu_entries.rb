FactoryBot.define do
  factory :menu_entry do
    menu
    menu_item
    price { (Faker::Commerce.price(range: 5.0..50.0) * 100).to_i }
  end
end
