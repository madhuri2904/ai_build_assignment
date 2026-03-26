class ProcessingRequest < ApplicationRecord
    STATUSES = %w[pending processing completed failed cancelled]
  
    validates :idempotency_key, presence: true, uniqueness: true
    validates :status, inclusion: { in: STATUSES }
  
    before_validation :set_default_status
  
    def set_default_status
      self.status ||= "pending"
      self.retry_count ||= 0
    end
  end