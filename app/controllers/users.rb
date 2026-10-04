JobVacancy::App.controllers :users do
  get :new, map: '/register' do
    @user = UserForm.new
    render 'users/new'
  end

  post :create do
    password_confirmation = params[:user_form][:password_confirmation]
    params[:user_form].reject! { |k, _| k == 'password_confirmation' }

    user = User.register(params[:user_form][:name], params[:user_form][:email], params[:user_form][:password])
    if params[:user_form][:password] != password_confirmation
      @user = UserForm.new
      flash.now[:error] = 'Passwords do not match'
      render 'users/new'
    end

    UserRepository.new.save(user)
    flash[:success] = 'User created'
    redirect '/'

  rescue ActiveModel::ValidationError => e
    @user = UserForm.new
    flash.now[:error] = e.model.errors.full_messages.join(', ')
    render 'users/new'
  rescue PasswordError
    @user = UserForm.new
    flash.now[:error] = 'Password must contain at least: 10 characters, 1 uppercase letter (A-Z), 1 number (0-9).'
    render 'users/new'
  end
end
