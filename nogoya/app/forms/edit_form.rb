class EditForm
  attr_accessor :name, :email, :new_password, :password_confirmation

  def self.from(a_user)
    form = EditForm.new
    form.name = a_user.name
    form.email = a_user.email
    form
  end
end
