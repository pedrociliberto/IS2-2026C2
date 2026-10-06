class MailerAdapter
  def send_contact_info_email(email, job_offer)
    JobVacancy::App.deliver(:notification, :contact_info_email, email, job_offer)
  end

  def send_inquiry_email(job_offer, inquiry)
    JobVacancy::App.deliver(:notification, :inquiry_email, job_offer, inquiry)
  end
end
