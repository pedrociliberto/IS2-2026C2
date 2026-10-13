require_relative '../models/job_vacancy_system'
require_relative '../spec/doubles/fixed_date_provider'
require_relative '../models/date_provider/real_date_provider'
require_relative 'mailers/mailer_adapter'
require_relative '../spec/doubles/mock_password_generator'
require_relative '../models/password_generator/secure_password_generator'
Dir[File.join(__dir__, 'repositories', '*.rb')].sort.each { |file| require file }

module JobVacancy
  class App < Padrino::Application
    register Padrino::Rendering
    register Padrino::Mailer
    register Padrino::Helpers

    enable :sessions

    set :date_provider, Padrino.env == :test ? FixedDateProvider.new(Date.today) : RealDateProvider.new
    set :password_generator, SecurePasswordGenerator.new
    set :job_vacancy_system,
        JobVacancySystem.new(JobOfferRepository.new, JobApplicationRepository.new(date_provider), UserRepository.new,
                             date_provider, MailerAdapter.new)

    def job_vacancy_system
      settings.job_vacancy_system
    end

    def date_provider
      settings.date_provider
    end

    def password_generator
      settings.password_generator
    end

    Padrino.configure :development, :test do
      set :delivery_method, file: {
        location: "#{Padrino.root}/tmp/emails"
      }
    end

    Padrino.configure :production do
      set :delivery_method, smtp: {
        address: ENV['SMTP_ADDRESS'],
        port: ENV['SMTP_PORT'],
        user_name: ENV['SMTP_USER'],
        password: ENV['SMTP_PASS'],
        authentication: :plain,
        enable_starttls_auto: true
      }
    end
  end
end
