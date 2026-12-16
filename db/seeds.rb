# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

require "yaml"

def seed_daily_quotes(path)
  quotes = YAML.safe_load_file(path, permitted_classes: [], aliases: false) || []

  quotes.each do |attrs|
    content = attrs.fetch("content").strip
    author  = attrs["author"].presence

    DailyQuote.find_or_create_by!(content: content) do |quote|
      quote.author = author
    end
  end

  puts "DailyQuotes seeded: #{DailyQuote.count} records (source: #{quotes.size} items)"
end

def seed_refresh_tips(path)
  tips = YAML.safe_load_file(path, permitted_classes: [], aliases: false) || []

  tips.each do |attrs|
    title       = attrs.fetch("title").strip
    description = attrs["description"].presence

    RefreshTip.find_or_create_by!(title: title) do |tip|
      tip.description = description
    end
  end

  puts "RefreshTips seeded: #{RefreshTip.count} records (source: #{tips.size} items)"
end

ActiveRecord::Base.transaction do
  seed_daily_quotes(Rails.root.join("db/seeds/daily_quotes.yml"))
  seed_refresh_tips(Rails.root.join("db/seeds/refresh_tips.yml"))
end
