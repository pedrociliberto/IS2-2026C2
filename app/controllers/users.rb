JobVacancy::App.controllers :users do
  get :new, map: '/register' do
    @user = UserForm.new
    render 'users/new'
  end

  post :create do
    password_confirmation = params[:user_form][:password_confirmation]
    params[:user_form].reject! { |k, _| k == 'password_confirmation' }

    if params[:user_form][:password] != password_confirmation
      @user = UserForm.new
      flash.now[:error] = 'Passwords do not match'
      render 'users/new'
    else
      job_vacancy_system.register_user(
        params[:user_form][:name],
        params[:user_form][:email],
        params[:user_form][:password]
      )
      flash[:success] = 'User created'
      redirect '/'
    end

  rescue ActiveModel::ValidationError => e
    @user = UserForm.new
    flash.now[:error] = e.model.errors.full_messages.join(', ')
    render 'users/new'
  rescue PasswordError
    @user = UserForm.new
    flash.now[:error] = 'Password must contain at least: 10 characters, 1 uppercase letter (A-Z), 1 number (0-9).'
    render 'users/new'
  end

  get :edit_profile, map: '/edit_profile' do
    @edit_form = EditForm.from(current_user)
    render 'users/edit'
  end

  post :update do
    password_confirmation = params[:edit_form][:password_confirmation]

    if params[:edit_form][:new_password] != password_confirmation
      @edit_form = EditForm.from(current_user)
      flash.now[:error] = 'Passwords do not match'
      return render('users/edit')
    end
    job_vacancy_system.edit_user_profile(current_user.id, params[:edit_form][:name], params[:edit_form][:new_password])
    if params[:edit_form][:new_password].present?
      flash[:success] = 'Profile updated. Log in again with your new data.'
      sign_out
      redirect '/login'
    else
      flash[:success] = 'Profile updated'
      redirect '/edit_profile'
    end
  rescue ActiveModel::ValidationError => e
    flash.now[:error] = e.model.errors.full_messages.join(', ')
    @edit_form = EditForm.from(current_user)
    render 'users/edit'
  rescue PasswordError
    flash.now[:error] = 'Password must contain at least: 10 characters, 1 uppercase letter (A-Z), 1 number (0-9).'
    @edit_form = EditForm.from(current_user)
    render 'users/edit'
  end
end
