def cargar_contenido_con_resumen(tipo, titulo, resumen)
  @contador_resumenes = (@contador_resumenes || 0) + 1
  id_omdb = "tt0000#{@contador_resumenes}"
  conector_catalogo.agregar_resumen(id_omdb, resumen)

  case tipo
  when :pelicula
    enviar_pelicula(PELICULA_POR_DEFECTO.merge(id_pelicula: "PELICOMP#{@contador_resumenes}",
                                               titulo:, id_omdb:))
  when :serie
    cargar_episodio_de_serie(SERIE_POR_DEFECTO.merge(id_serie: "SERCOMP#{@contador_resumenes}",
                                                     id_episodio: "EPCOMP#{@contador_resumenes}",
                                                     titulo_serie: titulo, id_omdb:))
  when :miniserie
    cargar_episodio_de_miniserie(
      MINISERIE_POR_DEFECTO.merge(id_serie: "MINICOMP#{@contador_resumenes}",
                                  id_episodio: "MEPCOMP#{@contador_resumenes}",
                                  titulo_serie: titulo, id_omdb:)
    )
  end
  expect(@response.status).to eq(201)
end

Dado('que existe la película {string} con resumen {string}') do |titulo, resumen|
  cargar_contenido_con_resumen(:pelicula, titulo, resumen)
end

Dado('que existe la serie {string} con resumen {string}') do |titulo, resumen|
  cargar_contenido_con_resumen(:serie, titulo, resumen)
end

Dado('que existe la miniserie {string} con resumen {string}') do |titulo, resumen|
  cargar_contenido_con_resumen(:miniserie, titulo, resumen)
end

Cuando('{string} comparte {string} con {string}') do |email, nombre_contenido, user_handle|
  @response = Faraday.post('/recomendaciones',
                           { email:, user_handle:, nombre_contenido: }.to_json,
                           HEADERS_JSON)
end

Entonces(
  '{string} recibe el título {string} y el resumen {string}'
) do |user_handle, titulo, resumen|
  expect([200, 201]).to include(@response.status)
  mensajes = conector_telegram_mock.contenidos_compartidos_para(user_handle)
  expect(mensajes).not_to be_empty
  ultimo = mensajes.last
  expect(ultimo[:titulo]).to eq(titulo)
  expect(ultimo[:resumen]).to eq(resumen)
end

Entonces('{string} recibe que el contenido se lo compartió {string}') do |user_handle, remitente|
  expect([200, 201]).to include(@response.status)
  mensajes = conector_telegram_mock.contenidos_compartidos_para(user_handle)
  expect(mensajes).not_to be_empty
  expect(mensajes.last[:compartido_por]).to eq(remitente)
end
