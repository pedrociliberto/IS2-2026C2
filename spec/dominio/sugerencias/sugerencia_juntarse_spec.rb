require_relative '../../../dominio/sugerencias/sugerencia_juntarse'

describe 'SugerenciaJuntarse' do
  let(:peli_drama1) { Pelicula.new('PELI001', 'El Padrino', 'Drama', 1972, Date.new(2020, 11, 10)) }
  let(:peli_drama2) { Pelicula.new('PELI002', 'Forrest Gump', 'Drama', 1994, Date.new(2020, 1, 1)) }
  let(:peli_comedia) do
    Pelicula.new('PELI003', 'Toy Story', 'Comedia', 1995, Date.new(2020, 11, 11))
  end
  let(:serie_drama) { Serie.new('SERIE001', 'Breaking Bad', 'Drama', 2008) }
  let(:episodio) { Episodio.new('EP001', 1, 'Pilot', 1, Date.new(2020, 1, 1)) }

  it 'deberia sugerir una película del género más likeado por el otro usuario' do
    catalogo = [peli_drama1, peli_drama2, peli_comedia]

    otro_usuario = Usuario.new('maria@mail.com', Chat.new(456, '@maria'), 'Maria', 'Gomez')
    contenidos_vistos = [peli_drama1, peli_drama2, peli_comedia]
    calificaciones = [
      Calificacion.new(otro_usuario, peli_drama1, 5),
      Calificacion.new(otro_usuario, peli_drama2, 4),
      Calificacion.new(otro_usuario, peli_comedia, 5)
    ]

    resultado = SugerenciaJuntarse.sugerir(catalogo, contenidos_vistos, calificaciones)

    expect([peli_drama1, peli_drama2]).to include(resultado.pelicula)
  end

  it 'deberia sugerir una película sin contar calificaciones menores a 4 para elegir el género' do
    catalogo = [peli_drama1, peli_drama2, peli_comedia]

    otro_usuario = Usuario.new('maria@mail.com', Chat.new(456, '@maria'), 'Maria', 'Gomez')
    contenidos_vistos = [peli_drama1, peli_drama2, peli_comedia]
    calificaciones = [
      Calificacion.new(otro_usuario, peli_drama1, 2),
      Calificacion.new(otro_usuario, peli_drama2, 3),
      Calificacion.new(otro_usuario, peli_comedia, 4)
    ]

    resultado = SugerenciaJuntarse.sugerir(catalogo, contenidos_vistos, calificaciones)

    expect(resultado.pelicula).to eq(peli_comedia)
  end

  it 'deberia sugerir una película sin contar likes en series o miniseries para elegir el género' do
    serie_drama.agregar_episodio(episodio)

    catalogo = [serie_drama, peli_drama1, peli_comedia]
    otro_usuario = Usuario.new('maria@mail.com', Chat.new(456, '@maria'), 'Maria', 'Gomez')
    contenidos_vistos = [serie_drama, peli_comedia]
    calificaciones = [
      Calificacion.new(otro_usuario, episodio, 5),
      Calificacion.new(otro_usuario, peli_comedia, 4)
    ]

    resultado = SugerenciaJuntarse.sugerir(catalogo, contenidos_vistos, calificaciones)

    expect(resultado.pelicula).to eq(peli_comedia)
  end

  it 'deberia sugerir una película de cualquier género en caso de empate ' \
  'entre géneros más likeados' do
    catalogo = [peli_drama1, peli_comedia]

    otro_usuario = Usuario.new('maria@mail.com', Chat.new(456, '@maria'), 'Maria', 'Gomez')
    contenidos_vistos = [peli_drama1, peli_comedia]
    calificaciones = [
      Calificacion.new(otro_usuario, peli_drama1, 5),
      Calificacion.new(otro_usuario, peli_comedia, 5)
    ]

    resultado = SugerenciaJuntarse.sugerir(catalogo, contenidos_vistos, calificaciones)

    expect([peli_drama1, peli_comedia]).to include(resultado.pelicula)
  end

  it 'deberia sugerir una película aunque el usuario consultado o el solicitante ' \
  'ya la hayan visto' do
    catalogo = [peli_drama1]

    otro_usuario = Usuario.new('maria@mail.com', Chat.new(456, '@maria'), 'Maria', 'Gomez')
    contenidos_vistos = [peli_drama1]
    calificaciones = [
      Calificacion.new(otro_usuario, peli_drama1, 5)
    ]

    resultado = SugerenciaJuntarse.sugerir(catalogo, contenidos_vistos, calificaciones)

    expect(resultado.pelicula).to eq(peli_drama1)
  end

  it 'deberia sugerir la última película subida si el otro usuario no vio contenido' do
    catalogo = [peli_drama1, peli_comedia]

    _otro_usuario = Usuario.new('maria@mail.com', Chat.new(456, '@maria'), 'Maria', 'Gomez')
    contenidos_vistos = []
    calificaciones = []

    resultado = SugerenciaJuntarse.sugerir(catalogo, contenidos_vistos, calificaciones)

    expect(resultado.pelicula).to eq(peli_comedia)
  end

  it 'deberia sugerir la última película subida si el otro usuario vio contenido ' \
  'pero no tiene likes de películas' do
    catalogo = [peli_drama1, peli_comedia]

    otro_usuario = Usuario.new('maria@mail.com', Chat.new(456, '@maria'), 'Maria', 'Gomez')
    contenidos_vistos = [peli_drama1]
    calificaciones = [
      Calificacion.new(otro_usuario, peli_drama1, 2)
    ]

    resultado = SugerenciaJuntarse.sugerir(catalogo, contenidos_vistos, calificaciones)

    expect(resultado.pelicula).to eq(peli_comedia)
  end

  it 'no deberia sugerir nada si no hay películas en el catálogo' do
    catalogo = []

    _otro_usuario = Usuario.new('maria@mail.com', Chat.new(456, '@maria'), 'Maria', 'Gomez')
    contenidos_vistos = []
    calificaciones = []

    resultado = SugerenciaJuntarse.sugerir(catalogo, contenidos_vistos, calificaciones)

    expect(resultado.pelicula).to be_nil
  end
end
