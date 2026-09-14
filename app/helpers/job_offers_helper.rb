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
    @job_offer = JobOfferForm.from(JobOfferRepository.new.find(offer_id)) # TODO: Move to system
    @job_application = JobApplicationForm.new
  end
end
