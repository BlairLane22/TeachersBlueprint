require 'rails_helper'

RSpec.describe "Analytics", type: :request do
  describe "GET /index" do
    it "returns http success" do
      get "/analytics/index"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /curriculum_coverage" do
    it "returns http success" do
      get "/analytics/curriculum_coverage"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /engagement_analytics" do
    it "returns http success" do
      get "/analytics/engagement_analytics"
      expect(response).to have_http_status(:success)
    end
  end

  describe "GET /time_balance" do
    it "returns http success" do
      get "/analytics/time_balance"
      expect(response).to have_http_status(:success)
    end
  end

end
