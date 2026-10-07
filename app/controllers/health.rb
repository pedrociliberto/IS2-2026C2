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

  post :date, csrf_protection: false do
    halt :not_found unless ENV['ENABLE_DATE_ENDPOINT'] == 'true'

    begin
      parsed_date = parse_to_date(params[:date])
    rescue Date::Error
      halt :bad_request
    end

    job_vacancy_system.date_provider = FixedDateProvider.new(parsed_date)
    settings.date_provider = job_vacancy_system.date_provider

    status :ok
  end

  post :reset_date, csrf_protection: false do
    halt :not_found unless ENV['ENABLE_DATE_ENDPOINT'] == 'true'

    job_vacancy_system.date_provider = RealDateProvider.new
    settings.date_provider = job_vacancy_system.date_provider
    status :ok
  end
end
