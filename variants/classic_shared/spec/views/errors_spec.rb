require "rails_helper"

RSpec.describe "errors", type: :view do
  {
    "not_found" => "Страница не найдена",
    "unacceptable" => "Неприемлемый формат",
    "unprocessable" => "Невозможно обработать запрос",
    "internal_server_error" => "Внутренняя ошибка сервера"
  }.each do |page, title|
    it "renders #{page} in the current locale" do
      I18n.with_locale(:ru) { render template: "errors/#{page}" }
      expect(rendered).to include(title, "Вернуться на главную")
    end
  end
end
