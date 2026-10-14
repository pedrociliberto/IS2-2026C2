JobVacancy::App.controllers :job_offers do
  get :my do
    @offers = JobOfferRepository.new.find_by_owner(current_user)
    render 'job_offers/my_offers'
  end

  get :index do
    @offers = JobOfferRepository.new.all_active_not_expired(date_provider.current_date)
    render 'job_offers/list'
  end

  get :new do
    @job_offer = JobOfferForm.new
    render 'job_offers/new'
  end

  get :latest do
    @offers = JobOfferRepository.new.all_active_not_expired(date_provider.current_date)
    render 'job_offers/list'
  end

  get :edit, with: :offer_id do
    @job_offer = JobOfferForm.from(JobOfferRepository.new.find(params[:offer_id]))
    # TODO: validate the current user is the owner of the offer
    render 'job_offers/edit'
  end

  get :applicants, with: :offer_id do
    @applicants = job_vacancy_system.applicants_for_job_offer(params[:offer_id])
    render 'job_offers/applicants'
  rescue StandardError => e
    flash[:error] = e.message
    redirect '/job_offers/my'
  end

  get :apply, with: :offer_id do
    setup_apply_view(params[:offer_id])
    # TODO: validate the current user is the owner of the offer
    render 'job_offers/apply'
  end

  post :search do
    @offers = JobOfferRepository.new.search_by_title(params[:q])
    render 'job_offers/list'
  end

  post :apply, with: :offer_id do
    @job_offer_id = params[:offer_id]
    first_name = params[:job_application_form][:applicant_first_name]
    last_name = params[:job_application_form][:applicant_last_name]
    email = params[:job_application_form][:applicant_email]
    birthdate = parse_to_date(params[:job_application_form][:applicant_birthdate])

    job_vacancy_system.apply_to_job_offer(first_name, last_name, email, birthdate, @job_offer_id)
    flash[:success] = 'Contact information sent.'
    redirect '/job_offers'
  rescue ActiveModel::ValidationError => e
    setup_apply_view(@job_offer_id)
    @errors = e.model.errors
    flash.now[:error] = 'Please review the errors'
    render 'job_offers/apply'
  rescue StandardError => e
    setup_apply_view(@job_offer_id)
    flash.now[:error] = e.message
    render 'job_offers/apply'
  end

  post :create do
    job_offer_parameters = JobOfferParameters.new(
      job_offer_params[:title],
      job_offer_params[:location],
      job_offer_params[:description],
      job_offer_params[:experience],
      parse_to_date(job_offer_params[:expiration_date]),
      current_user
    )
    job_vacancy_system.create_job_offer(job_offer_parameters)
    flash[:success] = 'Offer created'
    redirect '/job_offers/my'
  rescue ActiveModel::ValidationError => e
    render_with_errors('job_offers/new', e.model.errors)
  rescue StandardError => e
    errors = ActiveModel::Errors.new(JobOfferForm.new)
    errors.add(e.for_symbol, e.message)
    render_with_errors('job_offers/new', errors)
  end

  post :update, with: :offer_id do
    details = JobOfferDetails.new(
      current_user,
      job_offer_params[:title],
      job_offer_params[:location],
      job_offer_params[:description],
      job_offer_params[:experience]
    )
    @job_offer = JobOffer.new(details, parse_to_date(job_offer_params[:expiration_date]), date_provider.current_date,
                              nil, params[:offer_id])

    if JobOfferRepository.new.save(@job_offer)
      flash[:success] = 'Offer updated'
      redirect '/job_offers/my'
    end
  rescue ActiveModel::ValidationError => e
    render_with_errors('job_offers/edit', e.model.errors)
  rescue StandardError => e
    errors = ActiveModel::Errors.new(JobOfferForm.new)
    errors.add(e.for_symbol, e.message)
    render_with_errors('job_offers/edit', errors)
  end

  put :activate, with: :offer_id do
    @job_offer = JobOfferRepository.new.find(params[:offer_id])
    @job_offer.activate
    if JobOfferRepository.new.save(@job_offer)
      flash[:success] = 'Offer activated'
    else
      flash.now[:error] = 'Operation failed'
    end

    redirect '/job_offers/my'
  end

  get :inquire, with: :offer_id do
    @job_offer = JobOfferRepository.new.find(params[:offer_id])
    @inquiry = JobOfferInquiryForm.new
    render 'job_offers/inquire'
  end

  post :inquire, with: :offer_id do
    form = params[:job_offer_inquiry_form]
    job_vacancy_system.inquire(params[:offer_id], form[:name], form[:last_name], form[:email], form[:description])
    flash[:success] = 'Inquiry sent'
    redirect '/job_offers'
  rescue ActiveModel::ValidationError => e
    @job_offer = e.model.job_offer
    @errors = e.model.errors
    @inquiry = JobOfferInquiryForm.new
    flash.now[:error] = 'Please review the errors'
    render 'job_offers/inquire'
  end

  delete :destroy do
    deleted = begin
      job_vacancy_system.delete_job_offer(params[:offer_id])
    rescue StandardError
      nil
    end
    if deleted
      flash[:success] = 'Offer deleted'
    else
      flash.now[:error] = 'Offer could not be deleted'
    end
    redirect 'job_offers/my'
  end
end
