class MailerAdapter
  def send_contact_info_email(email, job_offer)
    JobVacancy::App.deliver(:notification, :contact_info_email, email, job_offer)
  end
end
