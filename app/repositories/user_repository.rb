class UserRepository < BaseRepository
  self.table_name = :users
  self.model_class = 'User'

  def find_by_email(email)
    row = dataset.first(email:)
    load_object(row) unless row.nil?
  end

  protected

  def changeset(user)
    {
      name: user.name,
      crypted_password: user.crypted_password,
      email: user.email
    }
  end

  def load_object(row)
    user = User.new(row[:name], row[:email], row[:crypted_password])
    user.id = row[:id]
    user.created_on = row[:created_on]
    user.updated_on = row[:updated_on]
    user
  end
end
