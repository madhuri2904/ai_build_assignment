class Api::V1::ProcessingRequestsController < ApplicationController
    def create
      key = request.headers["Idempotency-Key"]
  
      return render json: { error: "Idempotency-Key missing" }, status: 400 unless key
  
      record = ProcessingRequest.find_by(idempotency_key: key)
  
      if record
        return render json: record
      end
  
      record = ProcessingRequest.create!(
        idempotency_key: key,
        payload: params[:payload] || params.dig(:processing_request, :payload)
        )
        
      ProcessRequestJob.perform_later(record.id)
  
      render json: record, status: :created
    rescue ActiveRecord::RecordNotUnique
      retry
    end
  
    def show
      record = ProcessingRequest.find(params[:id])
      render json: record
    end
  
    def cancel
      record = ProcessingRequest.find(params[:id])
  
      if record.status == "completed"
        return render json: { error: "Cannot cancel completed request" }, status: 422
      end
  
      record.update!(
        cancelled_at: Time.current,
        status: "cancelled"
      )
  
      render json: record
    end
  end