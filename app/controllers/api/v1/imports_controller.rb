class Api::V1::ImportsController < ApplicationController
  def create
    json_payload = JSON.parse(request.body.read)
    result = MenuImporter.call(json_payload)

    if result.success?
      render json: {
        status: "Import completed",
        logs: result.logs,
        errors: result.errors
      }, status: :created
    else
      render json: {
        status: "Import failed",
        logs: result.logs,
        errors: result.errors
      }, status: :unprocessable_entity
    end
  rescue JSON::ParserError => e
    render json: {
      status: "Import failed",
      errors: [ "Invalid JSON format: #{e.message}" ]
    }, status: :bad_request
  end
end
