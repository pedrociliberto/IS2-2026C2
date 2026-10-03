# Helper methods defined here can be accessed in any controller or view in the application

JobVacancy::App.helpers do
  def job_offer_params
    params[:job_offer_form].to_h.symbolize_keys
  end

  def parse_to_date(date_string)
    Date.parse(date_string)
  rescue Date::Error
    nil
  end

  def setup_apply_view(offer_id)
    @job_offer = JobOfferForm.from(job_vacancy_system.rescue_job_offer(offer_id))
    @job_application = JobApplicationForm.new
  rescue StandardError => e
    flash[:error] = e.message
    redirect '/job_offers'
  end

  def render_new_with_errors(errors)
    @job_offer = JobOfferForm.new
    @errors = errors
    flash.now[:error] = 'Please review the errors'
    render 'job_offers/new'
  end
end
