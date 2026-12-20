module ApplicationHelper
  def weather_icon(weather)
    case weather
    when /雷/
      "⛈️"
    when /雪|ひょう/
      "❄️"
    when /雨/
      "🌧️"
    when /霧/
      "🌫️"
    when /時々/
      "🌤️"
    when /曇り/
      "☁️"
    when /晴れ/
      "☀️"
    else
      "🌤️"
    end
  end
end
