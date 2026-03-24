# frozen_string_literal: true

require "test_helper"

class AdminMetricsTest < ActionDispatch::IntegrationTest
  test "guest cannot access metrics" do
    sign_in users(:one)
    get admin_metrics_path
    assert_response :forbidden
  end

  test "admin sees metrics dashboard" do
    sign_in users(:two)
    get admin_metrics_path
    assert_response :success
    assert_match(/Metrics|Métricas/, response.body)
  end
end
