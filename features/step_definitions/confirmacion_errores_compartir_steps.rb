Entonces(
  'se le informa a {string} que el contenido {string} fue enviado a {string}'
) do |_email, titulo, _user_handle|
  expect(@response.status).to eq(201)
  expect(JSON.parse(@response.body)['titulo']).to eq(titulo)
end

Entonces(
  'se le informa a {string} que el usuario {string} no está registrado'
) do |_email, _user_handle|
  expect(@response.status).to eq(404)
  expect(JSON.parse(@response.body)['error']).to eq('El usuario no está registrado')
end

Entonces('se le informa a {string} que el contenido no existe') do |_email|
  expect(@response.status).to eq(404)
  expect(JSON.parse(@response.body)['error']).to eq('El contenido no existe')
end

Entonces(
  'se le informa a {string} que solo se pueden compartir películas, series o miniseries'
) do |_email|
  expect(@response.status).to eq(404)
  expect(JSON.parse(@response.body)['error']).to eq('El contenido no existe')
end
