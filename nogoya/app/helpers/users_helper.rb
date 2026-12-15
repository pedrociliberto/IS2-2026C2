# Helper methods defined here can be accessed in any controller or view in the application

JobVacancy::App.helpers do
  def password_confirmation_from(params)
    password_confirmation = params[:user_form][:password_confirmation]
    params[:user_form].delete('password_confirmation')
    password_confirmation
  end
end
