# frozen_string_literal: true

class ApplicationService
  class Result
    attr_reader :payload, :error

    def initialize(success:, payload: nil, error: nil)
      @success = success
      @payload = payload
      @error = error
    end

    def success?
      @success
    end

    def failure?
      !@success
    end
  end

  class Failure < StandardError
    attr_reader :error

    def initialize(message = nil, error: nil)
      @error = error
      super(message || error.to_s)
    end
  end

  def self.call(...)
    new(...).call
  end

  def self.call!(...)
    new(...).call!
  end

  def call!
    result = call
    raise Failure.new(error: result.error) if result.failure?

    result.payload
  end

  private

  def success(payload = nil)
    Result.new(success: true, payload: payload)
  end

  def failure(error = nil)
    Result.new(success: false, error: error)
  end
end
