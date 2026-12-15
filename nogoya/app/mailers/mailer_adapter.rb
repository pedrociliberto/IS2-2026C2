class MailerAdapter
  def send_contact_info_email(email, job_offer)
    JobVacancy::App.deliver(:notification, :contact_info_email, email, job_offer)
  end

  def send_inquiry_email(job_offer, inquiry)
    JobVacancy::App.deliver(:notification, :inquiry_email, job_offer, inquiry)
  end

  def send_password_recovery_email(user, temporary_password)
    JobVacancy::App.deliver(:notification, :password_recovery_email, user, temporary_password)
  end
end
