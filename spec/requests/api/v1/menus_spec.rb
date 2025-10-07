require 'rails_helper'

RSpec.describe "Api::V1::Menus", type: :request do
  let!(:menus) { create_list(:menu, 10) }
  let(:menu_id) { menus.first.id }

  describe "GET /api/v1/menus" do
    before { get '/api/v1/menus' }

    it "returns menus" do
      expect(json_response).not_to be_empty
      expect(json_response.size).to eq(10)
    end

    it "returns status code 200" do
      expect(response).to have_http_status(200)
    end
  end

  describe "GET /api/v1/menus/:id" do
    before { get "/api/v1/menus/#{menu_id}" }

    context "when the record exists" do
      it "returns the menu" do
        expect(json_response).not_to be_empty
        expect(json_response['id']).to eq(menu_id)
      end

      it "returns status code 200" do
        expect(response).to have_http_status(200)
      end
    end

    context "when the record does not exist" do
      let(:menu_id) { 999 }

      it "returns status code 404" do
        expect(response).to have_http_status(404)
      end

      it "returns a not found message" do
        expect(response.body).to match(/Couldn't find Menu/)
      end
    end
  end

  describe "POST /api/v1/menus" do
    let(:valid_attributes) { { menu: { name: 'Dinner Menu' } } }

    context "when the request is valid" do
      before { post '/api/v1/menus', params: valid_attributes }

      it "creates a menu" do
        expect(json_response['name']).to eq('Dinner Menu')
      end

      it "returns status code 201" do
        expect(response).to have_http_status(201)
      end
    end

    context "when the request is invalid" do
      before { post '/api/v1/menus', params: { menu: { name: nil } } }

      it "returns status code 422" do
        expect(response).to have_http_status(422)
      end

      it "returns a validation failure message" do
        expect(response.body).to match(/can't be blank/)
      end
    end
  end

  describe "PUT /api/v1/menus/:id" do
    let(:valid_attributes) { { menu: { name: 'Updated Menu' } } }

    context "when the record exists" do
      before { put "/api/v1/menus/#{menu_id}", params: valid_attributes }

      it "updates the record" do
        expect(json_response['name']).to eq('Updated Menu')
      end

      it "returns status code 200" do
        expect(response).to have_http_status(200)
      end
    end
  end

  describe "DELETE /api/v1/menus/:id" do
    before { delete "/api/v1/menus/#{menu_id}" }

    it "returns status code 204" do
      expect(response).to have_http_status(204)
    end
  end
end
