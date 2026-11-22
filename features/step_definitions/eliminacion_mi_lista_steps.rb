def eliminar_de_mi_lista(email, nombre_contenido)
  ruta = "/mi-lista?#{URI.encode_www_form(email:, nombre_contenido:)}"
  @response = Faraday.delete(ruta, nil, HEADERS_JSON)
end

Dado('que {string} eliminó {string} de su lista') do |email, nombre_contenido|
  eliminar_de_mi_lista(email, nombre_contenido)
  expect(@response.status).to eq(200)
end

Cuando('{string} solicita eliminar {string} de su lista') do |email, nombre_contenido|
  eliminar_de_mi_lista(email, nombre_contenido)
end

Entonces('se informa que {string} fue eliminado de su lista') do |titulo|
  expect(@response.status).to eq(200)
  expect(cuerpo_de_respuesta['titulo']).to eq(titulo)
end

Entonces('la solicitud falla indicando que el contenido no se encuentra en su lista') do
  esperar_rechazo(404, MENSAJES_MI_LISTA[:no_esta_en_lista])
end
