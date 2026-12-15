OPCION_AGREGAR = 'Agregar'.freeze
OPCION_AHORA_NO = 'Ahora no'.freeze

def contenido_compartido_con(user_handle, titulo)
  compartidos = conector_telegram_mock.contenidos_compartidos_para(user_handle)
  compartido = compartidos.find { |contenido| contenido[:titulo] == titulo }
  expect(compartido).not_to be_nil
  compartido
end

def opciones_recibidas_para(user_handle, titulo)
  contenido_compartido_con(user_handle, titulo)[:opciones]
end

def elegir_opcion(user_handle, opcion, titulo)
  compartido = contenido_compartido_con(user_handle, titulo)
  expect(compartido[:opciones]).to include(opcion)
  @decision = { opcion:, titulo: }
  return unless opcion == OPCION_AGREGAR

  cuerpo = { email: compartido[:email_destino], nombre_contenido: titulo }
  @respuesta_decision = Faraday.post('/mi-lista', cuerpo.to_json, HEADERS_JSON)
end

Dado('que {string} compartió {string} con {string}') do |email, nombre_contenido, user_handle|
  respuesta = Faraday.post('/recomendaciones',
                           { email:, user_handle:, nombre_contenido: }.to_json,
                           HEADERS_JSON)
  expect([200, 201]).to include(respuesta.status)
end

Dado('que {string} ya tiene {string} en su lista') do |email, nombre_contenido|
  agregar_a_mi_lista(email, nombre_contenido)
  expect(@response.status).to eq(201)
end

Cuando('{string} elige {string} para {string}') do |user_handle, opcion, titulo|
  elegir_opcion(user_handle, opcion, titulo)
end

Entonces(
  '{string} recibe las opciones {string} y {string} para {string}'
) do |user_handle, primera_opcion, segunda_opcion, titulo|
  expect(opciones_recibidas_para(user_handle, titulo)).to eq([primera_opcion, segunda_opcion])
end

Entonces(
  '{string} todavía puede elegir entre {string} y {string} para {string}'
) do |user_handle, primera_opcion, segunda_opcion, titulo|
  expect(opciones_recibidas_para(user_handle, titulo)).to eq([primera_opcion, segunda_opcion])
end

Entonces('{string} se encuentra en la lista de {string}') do |titulo, email|
  expect(titulos_en_mi_lista(email)).to include(titulo)
end

Entonces('{string} no se encuentra en la lista de {string}') do |titulo, email|
  expect(titulos_en_mi_lista(email)).not_to include(titulo)
end

Entonces('se le informa que {string} fue agregada a su lista') do |titulo|
  expect(@respuesta_decision.status).to eq(201)
  expect(JSON.parse(@respuesta_decision.body)['titulo']).to eq(titulo)
end

Entonces('se le informa que {string} ya fue agregada a su lista anteriormente') do |titulo|
  expect(@respuesta_decision.status).to eq(409)
  expect(JSON.parse(@respuesta_decision.body)['titulo']).to eq(titulo)
end

Entonces('se le informa que puede buscar {string} luego en la plataforma') do |titulo|
  expect(@decision).to eq(opcion: OPCION_AHORA_NO, titulo:)
  expect(@respuesta_decision).to be_nil
end
