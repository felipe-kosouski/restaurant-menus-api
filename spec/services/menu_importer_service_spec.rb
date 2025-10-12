require 'rails_helper'

RSpec.describe MenuImporter, type: :service do
  let(:valid_json_data) do
    {
      "restaurants" => [
        {
          "name" => "Poppo's Cafe",
          "menus" => [
            {
              "name" => "Lunch",
              "menu_items" => [
                { "name" => "Burger", "price" => 9.00 },
                { "name" => "Small Salad", "price" => 5.00 }
              ]
            },
            {
              "name" => "Dinner",
              "menu_items" => [
                { "name" => "Burger", "price" => 15.00 },
                { "name" => "Large Salad", "price" => 8.00 }
              ]
            }
          ]
        },
        {
          "name" => "Casa del Poppo",
          "menus" => [
            {
              "name" => "Lunch",
              "dishes" => [
                { "name" => "Chicken Wings", "price" => 9.50 },
                { "name" => "Burger", "price" => 11.00 }
              ]
            }
          ]
        }
      ]
    }.deep_stringify_keys
  end

  let(:partially_invalid_json_data) do
    {
      "restaurants" => [
        {
          "name" => "The Stable Table",
          "menus" => [ { "name" => "Staples", "menu_items" => [ { "name" => "Bread Basket", "price" => 4.50 } ] } ]
        },
        {
          "name" => "The Shaky Spoon",
          "menus" => [ { "name" => "Specials", "menu_items" => [ { "name" => "Mystery Meat" } ] } ]
        }
      ]
    }.deep_stringify_keys
  end

  let(:invalid_format_json_data) do
    { "restaurant" => { "name" => "Wrong Format Cafe" } }.deep_stringify_keys
  end

  describe ".call" do
    context "with a valid, multi-restaurant file" do
      it "creates all necessary records" do
        expect { described_class.call(valid_json_data) }
          .to change(Restaurant, :count).by(2)
                                        .and change(Menu, :count).by(3)
                                                                 .and change(MenuItem, :count).by(4)
                                                                                              .and change(MenuEntry, :count).by(6)
      end

      it "returns a successful result object" do
        result = described_class.call(valid_json_data)
        expect(result.success?).to be true
        expect(result.errors).to be_empty
        expect(result.logs).to include("--- Processing Restaurant #1 ---")
        expect(result.logs).to include("--- Processing Restaurant #2 ---")
        expect(result.logs).to include("Found or created restaurant: 'Casa del Poppo'")
      end
    end

    context "with a partially invalid file" do
      it "imports the valid restaurant but not the invalid one" do
        expect { described_class.call(partially_invalid_json_data) }
          .to change(Restaurant, :count).by(1)
                                        .and change(Menu, :count).by(1)
                                                                 .and change(MenuItem, :count).by(1)
                                                                                              .and change(MenuEntry, :count).by(1)

        expect(Restaurant.find_by(name: "The Stable Table")).to be_present
        expect(Restaurant.find_by(name: "The Shaky Spoon")).to be_nil
      end

      it "returns a failed result object with specific errors" do
        result = described_class.call(partially_invalid_json_data)
        expect(result.success?).to be false
        expect(result.errors).not_to be_empty
        expect(result.errors.first).to include("Failed to import restaurant 'The Shaky Spoon'")
      end
    end

    context "with a structurally invalid file" do
      it "does not import any records" do
        expect { described_class.call(invalid_format_json_data) }
          .to change(Restaurant, :count).by(0)
      end

      it "returns a failed result with a format error" do
        result = described_class.call(invalid_format_json_data)
        expect(result.success?).to be false
        expect(result.errors.first).to eq("Invalid data format: Top level 'restaurants' array not found")
      end
    end
  end
end
