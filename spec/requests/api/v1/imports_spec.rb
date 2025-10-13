require 'rails_helper'

RSpec.describe "Api::V1::Imports", type: :request do
  let(:valid_json_data) do
    {
      "restaurants" => [
        {
          "name" => "Test Restaurant",
          "menus" => [
            {
              "name" => "Lunch",
              "menu_items" => [
                { "name" => "Burger", "price" => 9.00 },
                { "name" => "Salad", "price" => 5.00 }
              ]
            }
          ]
        }
      ]
    }
  end

  let(:invalid_json_data) do
    {
      "restaurant" => { "name" => "Wrong Format" }
    }
  end

  let(:partially_invalid_json_data) do
    {
      "restaurants" => [
        {
          "name" => "Valid Restaurant",
          "menus" => [
            {
              "name" => "Menu",
              "menu_items" => [
                { "name" => "Item", "price" => 5.00 }
              ]
            }
          ]
        },
        {
          "name" => "Invalid Restaurant",
          "menus" => [
            {
              "name" => "Menu",
              "menu_items" => [
                { "name" => "Item without price" }
              ]
            }
          ]
        }
      ]
    }
  end

  describe "POST /api/v1/imports" do
    context "with valid JSON data" do
      it "returns a created status" do
        post "/api/v1/imports", params: valid_json_data.to_json, headers: { "Content-Type" => "application/json" }

        expect(response).to have_http_status(:created)
      end

      it "returns success status in response body" do
        post "/api/v1/imports", params: valid_json_data.to_json, headers: { "Content-Type" => "application/json" }

        expect(json_response["status"]).to eq("Import completed")
      end

      it "includes logs in the response" do
        post "/api/v1/imports", params: valid_json_data.to_json, headers: { "Content-Type" => "application/json" }

        expect(json_response["logs"]).to be_an(Array)
        expect(json_response["logs"]).to include(match(/Processing Restaurant/))
      end

      it "creates the restaurant and related records" do
        expect {
          post "/api/v1/imports", params: valid_json_data.to_json, headers: { "Content-Type" => "application/json" }
        }.to change(Restaurant, :count).by(1)
                                       .and change(Menu, :count).by(1)
                                                                .and change(MenuItem, :count).by(2)
                                                                                             .and change(MenuEntry, :count).by(2)
      end
    end

    context "with invalid JSON structure" do
      it "returns unprocessable entity status" do
        post "/api/v1/imports", params: invalid_json_data.to_json, headers: { "Content-Type" => "application/json" }

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "returns failed status in response body" do
        post "/api/v1/imports", params: invalid_json_data.to_json, headers: { "Content-Type" => "application/json" }

        expect(json_response["status"]).to eq("Import failed")
      end

      it "includes format error in errors array" do
        post "/api/v1/imports", params: invalid_json_data.to_json, headers: { "Content-Type" => "application/json" }

        expect(json_response["errors"]).to include("Invalid data format: Top level 'restaurants' array not found")
      end

      it "does not create any records" do
        expect {
          post "/api/v1/imports", params: invalid_json_data.to_json, headers: { "Content-Type" => "application/json" }
        }.not_to change(Restaurant, :count)
      end
    end

    context "with partially invalid data" do
      it "returns unprocessable entity status" do
        post "/api/v1/imports", params: partially_invalid_json_data.to_json, headers: { "Content-Type" => "application/json" }

        expect(response).to have_http_status(:unprocessable_entity)
      end

      it "imports valid restaurants and skips invalid ones" do
        expect {
          post "/api/v1/imports", params: partially_invalid_json_data.to_json, headers: { "Content-Type" => "application/json" }
        }.to change(Restaurant, :count).by(1)

        expect(Restaurant.find_by(name: "Valid Restaurant")).to be_present
        expect(Restaurant.find_by(name: "Invalid Restaurant")).to be_nil
      end

      it "includes both logs and errors in response" do
        post "/api/v1/imports", params: partially_invalid_json_data.to_json, headers: { "Content-Type" => "application/json" }

        expect(json_response["logs"]).not_to be_empty
        expect(json_response["errors"]).not_to be_empty
      end
    end

    context "with malformed JSON" do
      it "returns bad request status" do
        post "/api/v1/imports", params: "{ invalid json }", headers: { "Content-Type" => "application/json" }

        expect(response).to have_http_status(:bad_request)
      end

      it "returns JSON parse error message" do
        post "/api/v1/imports", params: "{ invalid json }", headers: { "Content-Type" => "application/json" }

        expect(json_response["status"]).to eq("Import failed")
        expect(json_response["errors"].first).to match(/Invalid JSON format/)
      end

      it "does not create any records" do
        expect {
          post "/api/v1/imports", params: "{ invalid json }", headers: { "Content-Type" => "application/json" }
        }.not_to change(Restaurant, :count)
      end
    end

    context "with empty body" do
      it "returns bad request status" do
        post "/api/v1/imports", params: "", headers: { "Content-Type" => "application/json" }

        expect(response).to have_http_status(:bad_request)
      end
    end

    context "with dishes instead of menu_items" do
      let(:dishes_json_data) do
        {
          "restaurants" => [
            {
              "name" => "Casa del Poppo",
              "menus" => [
                {
                  "name" => "Lunch",
                  "dishes" => [
                    { "name" => "Pasta", "price" => 12.00 }
                  ]
                }
              ]
            }
          ]
        }
      end

      it "successfully imports with dishes key" do
        post "/api/v1/imports", params: dishes_json_data.to_json, headers: { "Content-Type" => "application/json" }

        expect(response).to have_http_status(:created)
        expect(Restaurant.find_by(name: "Casa del Poppo")).to be_present
      end
    end
  end
end
