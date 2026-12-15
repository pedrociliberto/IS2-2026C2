require File.expand_path("#{File.dirname(__FILE__)}/../../config/boot")

require 'capybara/cucumber'
require 'rspec/expectations'

require 'simplecov'

SimpleCov.start do
  root(File.join(File.dirname(__FILE__), '..', '..'))
  coverage_dir 'reports/coverage'
  add_filter '/spec/'
  add_filter '/features/'
  add_filter '/admin/'
  add_filter '/db/'
  add_filter '/config/'
  add_group 'Models', 'app/models'
  add_group 'Controllers', 'app/controllers'
  add_group 'Helpers', 'app/helpers'
end

user_repository = UserRepository.new
unless user_repository.all.count.positive?
  user = User.register_with_strong_password('Offerer', 'offerer@test.com', 'Large_Passw0rd!1')

  user_repository.save(user)
end

Before do
  FileUtils.rm_rf("#{Padrino.root}/tmp/emails")
  page.driver.post('/date', date: '2026-01-01')
end

Around do |_scenario, block|
  DB.transaction(rollback: :always, auto_savepoint: true) { block.call }
end

# Capybara.default_driver = :selenium
Capybara.app = JobVacancy::App.tap { |app| }
