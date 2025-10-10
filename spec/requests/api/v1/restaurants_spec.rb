require 'rails_helper'

RSpec.describe "Api::V1::Restaurants", type: :request do
  let!(:restaurants) { create_list(:restaurant, 10) }
  let(:restaurant_id) { restaurants.first.id }

  describe 'GET /api/v1/restaurants' do
    before { get "/api/v1/restaurants" }

    it 'returns restaurants' do
      expect(json_response).not_to be_empty
      expect(json_response.size).to eq(10)
    end

    it 'returns the correct structure for a restaurant' do
      expect(json_response.first.keys).to contain_exactly('id', 'name')
    end

    it 'returns status code 200' do
      expect(response).to have_http_status(200)
    end
  end

  describe 'GET /api/v1/restaurants/:id' do
    before { get "/api/v1/restaurants/#{restaurant_id}" }

    context 'when the record exists' do
      it 'returns the restaurant' do
        expect(json_response).not_to be_empty
        expect(json_response['id']).to eq(restaurant_id)
      end

      it 'returns status code 200' do
        expect(response).to have_http_status(200)
      end
    end

    context 'when the record does not exist' do
      let(:restaurant_id) { 999 }

      it 'returns status code 404' do
        expect(response).to have_http_status(404)
      end

      it 'returns a not found message' do
        expect(response.body).to match(/Couldn't find Restaurant/)
      end
    end
  end

  describe 'POST /api/v1/restaurants' do
    let(:valid_attributes) { { restaurant: { name: 'New Restaurant' } } }

    context 'when the request is valid' do
      before { post '/api/v1/restaurants', params: valid_attributes }

      it 'creates a restaurant' do
        expect(json_response['name']).to eq('New Restaurant')
      end

      it 'returns status code 201' do
        expect(response).to have_http_status(201)
      end
    end

    context 'when the request is invalid' do
      before { post '/api/v1/restaurants', params: { restaurant: { name: '' } } }

      it 'returns status code 422' do
        expect(response).to have_http_status(422)
      end

      it 'returns a validation failure message' do
        expect(json_response['name']).to include("can't be blank")
      end
    end
  end

  describe 'PUT /api/v1/restaurants/:id' do
    let(:valid_attributes) { { restaurant: { name: 'Updated Restaurant' } } }

    context 'when the record exists' do
      before { put "/api/v1/restaurants/#{restaurant_id}", params: valid_attributes }

      it 'updates the record' do
        expect(json_response['name']).to eq('Updated Restaurant')
      end

      it 'returns status code 200' do
        expect(response).to have_http_status(200)
      end
    end

    context 'when the record does not exist' do
      let(:restaurant_id) { 999 }

      before { put "/api/v1/restaurants/#{restaurant_id}", params: valid_attributes }

      it 'returns status code 404' do
        expect(response).to have_http_status(404)
      end

      it 'returns a not found message' do
        expect(response.body).to match(/Couldn't find Restaurant/)
      end
    end
  end

  describe 'DELETE /api/v1/restaurants/:id' do
    before { delete "/api/v1/restaurants/#{restaurant_id}" }

    it 'returns status code 204' do
      expect(response).to have_http_status(204)
    end

    it 'deletes the restaurant' do
      expect(Restaurant.exists?(id: restaurant_id)).to be_falsey
    end
  end
end
