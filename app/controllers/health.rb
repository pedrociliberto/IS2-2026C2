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

  post :date do
    halt :not_found unless Padrino.env == :test

    begin
      _parsed_date = parse_to_date(Date.parse(params[:date]))
    rescue Date::Error
      halt :bad_request
    end

    # date_provider.set_current_date(parsed_date)
    status :ok
  end
end
