require_relative '../models/job_vacancy_system'
Dir[File.join(__dir__, 'repositories', '*.rb')].sort.each { |file| require file }

module JobVacancy
  class App < Padrino::Application
    register Padrino::Rendering
    register Padrino::Mailer
    register Padrino::Helpers

    enable :sessions

    set :job_vacancy_system, JobVacancySystem.new(JobOfferRepository.new, JobApplicationRepository.new)

    def job_vacancy_system
      settings.job_vacancy_system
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
