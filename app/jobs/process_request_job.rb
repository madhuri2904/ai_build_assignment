class ProcessRequestJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: :exponentially_longer, attempts: 3

  def perform(request_id)
    request = ProcessingRequest.find(request_id)

    return if request.status == "completed"
    return if request.status == "cancelled"

    request.with_lock do
      return if request.status == "completed"
      request.update!(status: "processing")
    end

    Rails.logger.info("Processing request #{request.id}")

    simulate_external_service

    request.update!(status: "completed")

  rescue => e
    request.increment!(:retry_count)

    if request.retry_count >= 3
      request.update!(status: "failed")
    end

    Rails.logger.error("Failure processing #{request.id} - #{e.message}")

    raise e
  end

  def simulate_external_service
    sleep 10
    raise "Random downstream failure" if rand < 0.4
  end
end