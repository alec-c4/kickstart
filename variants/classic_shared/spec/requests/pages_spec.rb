require "rails_helper"

RSpec.describe "Pages", type: :request do
  describe "GET /terms" do
    it "returns http success" do
      get "/terms"
      expect(response).to have_http_status(:success)
    end

    it "renders in the current locale" do
      I18n.with_locale(:ru) { get "/terms" }
      expect(response.body).to include("Условия использования")
    end
  end

  describe "GET /privacy" do
    it "returns http success" do
      get "/privacy"
      expect(response).to have_http_status(:success)
    end

    it "renders in the current locale" do
      I18n.with_locale(:ru) { get "/privacy" }
      expect(response.body).to include("Политика конфиденциальности")
    end
  end
end
