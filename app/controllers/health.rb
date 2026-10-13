JobVacancy::App.controllers :health do
  get :index do
    logger.debug 'health'
    UserRepository.new.all
    content_type 'application/json'
    {
      web: 'ok',
      db: 'ok'
    }.to_json
  end

  get :version do
    Version.current
  end

  get :reset do
    JobApplicationRepository.new.delete_all
    JobOfferRepository.new.delete_all
    UserRepository.new.delete_all
  end

  post :date, map: '/date', csrf_protection: false do
    halt :not_found unless ENV['ENABLE_TEST_ENDPOINTS'] == 'true'

    begin
      parsed_date = parse_to_date(params[:date])
    rescue Date::Error
      halt :bad_request
    end

    job_vacancy_system.date_provider = FixedDateProvider.new(parsed_date)
    settings.date_provider = job_vacancy_system.date_provider

    status :ok
  end

  post :reset_date, map: '/reset_date', csrf_protection: false do
    halt :not_found unless ENV['ENABLE_TEST_ENDPOINTS'] == 'true'

    job_vacancy_system.date_provider = RealDateProvider.new
    settings.date_provider = job_vacancy_system.date_provider
    status :ok
  end

  post :temporary_password, map: '/temporary_password', csrf_protection: false do
    halt :not_found unless ENV['ENABLE_TEST_ENDPOINTS'] == 'true'

    temporary_password = params[:temporary_password]
    settings.password_generator = MockPasswordGenerator.new(temporary_password)
    status :ok
  rescue PasswordError
    halt :bad_request
  end

  post :reset_temporary_password, map: '/reset_temporary_password', csrf_protection: false do
    halt :not_found unless ENV['ENABLE_TEST_ENDPOINTS'] == 'true'

    settings.password_generator = SecurePasswordGenerator.new
    status :ok
  end
end
