##
# Mailer methods can be defined using the simple format:
#
# email :registration_email do |name, user|
#   from 'admin@site.com'
#   to   user.email
#   subject 'Welcome to the site!'
#   locals  :name => name
#   content_type 'text/html'       # optional, defaults to plain/text
#   via     :sendmail              # optional, to smtp if defined, otherwise sendmail
#   render  'registration_email'
# end
#
# You can set the default delivery settings from your app through:
#
#   set :delivery_method, :smtp => {
#     :address         => 'smtp.yourserver.com',
#     :port            => '25',
#     :user_name       => 'user',
#     :password        => 'pass',
#     :authentication  => :plain, # :plain, :login, :cram_md5, no auth by default
#     :domain          => "localhost.localdomain" # the HELO domain provided
#                         by the client to the server
#   }
#
# or sendmail (default):
#
#   set :delivery_method, :sendmail
#
# or for tests:
#
#   set :delivery_method, :test
#
# or storing emails locally:
#
#   set :delivery_method, :file => {
#     :location => "#{Padrino.root}/tmp/emails",
#   }
#
# and then all delivered mail will use these settings unless otherwise specified.
#

JobVacancy::App.mailer :notification do
  email :contact_info_email do |to_email, job_offer|
    from 'Job Vacancy <no_reply@jobvacancy.com.ar>'
    to to_email
    subject 'Job Application: Contact information'
    locals(job_offer:)
    content_type :plain
    render 'notification/contant_info_email'
  end
  email :inquiry_email do |job_offer, inquiry|
    from 'Job Vacancy <no_reply@jobvacancy.com.ar>'
    to job_offer.owner.email
    subject "Job Inquiry: #{job_offer.title}"
    locals(job_offer:, inquiry:)
    content_type :plain
    render 'notification/inquiry_email'
  end
  email :password_recovery_email do |user, temporary_password|
    from 'Job Vacancy <no_reply@jobvacancy.com.ar>'
    to user.email
    subject 'Password recovery'
    locals(user:, temporary_password:)
    content_type :plain
    render 'notification/password_recovery_email'
  end
end
