require "rails_helper"

RSpec.describe "Landing", type: :request do
  describe "GET /home" do
    it "returns http success" do
      get "/"
      expect(response).to have_http_status(:success)
    end

    it "renders in the current locale" do
      I18n.with_locale(:ru) { get "/" }
      expect(response.body).to include("Руководства Rails")
    end
  end

  describe "GET /about" do
    it "returns http success" do
      get "/about"
      expect(response).to have_http_status(:success)
    end

    it "renders in the current locale" do
      I18n.with_locale(:ru) { get "/about" }
      expect(response.body).to include("О нас")
    end
  end
end
