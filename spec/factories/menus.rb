FactoryBot.define do
  factory :menu do
    name { Faker::Food.ethnic_category }
  end
end
