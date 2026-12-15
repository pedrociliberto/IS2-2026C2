def intentar_registro(nombre, apellido, email)
  headers = { 'Content-Type' => 'application/json' }
  respuesta_put = Faraday.put("/usuarios/#{CHAT_ID}", { estado: 'registrando' }.to_json, headers)
  expect(respuesta_put.status).to eq(200)
  @response = Faraday.patch("/usuarios/#{CHAT_ID}",
                            { nombre:, apellido:, email:, estado: 'disponible' }.to_json, headers)
end

Cuando('intento registrarme con el correo {string}') do |email|
  @resultado_registro = intentar_registro('Juan', 'Perez', email)
end

Cuando('intento registrarme con el nombre {string}') do |nombre|
  @resultado_registro = intentar_registro(nombre, 'Perez', 'juan.perez@gmail.com')
end

Cuando('intento registrarme con el apellido {string}') do |apellido|
  @resultado_registro = intentar_registro('Juan', apellido, 'juan.perez@gmail.com')
end

Cuando(
  'intento registrarme con nombre {string}, apellido {string} y correo {string}'
) do |nombre, apellido, email|
  @resultado_registro = intentar_registro(nombre, apellido, email)
end

Cuando(
  'reintento registrarme con nombre {string}, apellido {string} y correo {string}'
) do |nombre, apellido, email|
  step %(intento registrarme con nombre "#{nombre}", apellido "#{apellido}" y correo "#{email}")
end

Cuando(
  'finalmente ingreso nombre {string}, apellido {string} y correo {string} válidos'
) do |nombre, apellido, email|
  step %(intento registrarme con nombre "#{nombre}", apellido "#{apellido}" y correo "#{email}")
end

Dado('que existe una cuenta registrada con el correo {string}') do |email|
  headers = { 'Content-Type' => 'application/json' }
  respuesta_put = Faraday.put("/usuarios/#{CHAT_ID}", { estado: 'registrando' }.to_json, headers)
  expect(respuesta_put.status).to eq(200)
  @response = Faraday.patch("/usuarios/#{CHAT_ID}",
                            { nombre: 'Juan', apellido: 'Perez', email:, estado: 'disponible' }
                            .to_json, headers)
  expect(@response.status).to eq(200)
end

Entonces('veo un mensaje de error indicando que el formato del correo electrónico es inválido') do
  expect(@response.status).to eq(400)
  expect(JSON.parse(@response.body)['error']).to eq('Formato de correo electrónico inválido')
end

Entonces('veo un mensaje de error indicando que el nombre debe ser una cadena válida') do
  expect(@response.status).to eq(400)
  expect(JSON.parse(@response.body)['error']).to eq('El nombre debe ser una cadena válida')
end

Entonces('veo un mensaje de error indicando que el apellido debe ser una cadena válida') do
  expect(@response.status).to eq(400)
  expect(JSON.parse(@response.body)['error']).to eq('El apellido debe ser una cadena válida')
end

Entonces(
  'veo un mensaje de error indicando que ni el nombre ni el apellido pueden contener números'
) do
  expect(@response.status).to eq(400)
  expect(JSON.parse(@response.body)['error']).to eq(
    'Ni el nombre ni el apellido pueden contener números'
  )
end

Entonces(
  'veo un mensaje de error indicando que el correo electrónico ya se encuentra registrado'
) do
  expect(@response.status).to eq(400)
  expect(JSON.parse(@response.body)['error']).to eq('El correo electrónico ya está registrado')
end

Entonces('se me solicita ingresar los datos nuevamente') do
  respuesta = Faraday.get("/usuarios/#{CHAT_ID}/chat")
  expect(respuesta.status).to eq(200)
  expect(JSON.parse(respuesta.body)['estado']).to eq('registrando')
end

Entonces('veo un mensaje de error solicitando ingresar los datos nuevamente') do
  step %(se me solicita ingresar los datos nuevamente)
end

Entonces('veo una confirmación de registro exitoso') do
  step %(la cuenta se crea exitosamente)
end
