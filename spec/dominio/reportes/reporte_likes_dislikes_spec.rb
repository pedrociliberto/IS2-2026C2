require_relative '../../../dominio/reportes/reporte_likes_dislikes'

describe 'ReporteLikesDislikes' do
  let(:usuario) { Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez') }
  let(:pelicula) do
    Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
  end

  it 'deberia ser igual a otro reporte con el mismo contenido y calificaciones' do
    reporte1 = ReporteLikesDislikes.new(pelicula, 1, 0)
    reporte2 = ReporteLikesDislikes.new(pelicula, 1, 0)

    expect(reporte1).to eq(reporte2)
  end

  it 'deberia conocer el tipo de contenido que reporta' do
    reporte = ReporteLikesDislikes.new(pelicula, 1, 0)
    expect(reporte.tipo_contenido).to eq('pelicula')
  end

  it 'deberia conocer el identificador del contenido que reporta' do
    reporte = ReporteLikesDislikes.new(pelicula, 1, 0)
    expect(reporte.identificador_contenido).to eq('PELI001')
  end

  it 'deberia conocer el título del contenido que reporta' do
    reporte = ReporteLikesDislikes.new(pelicula, 1, 0)
    expect(reporte.titulo_contenido).to eq('Inception')
  end

  it 'deberia crear un reporte para una película con las calificaciones dadas' do
    calificacion1 = Calificacion.new(usuario, pelicula, 4)
    calificacion2 = Calificacion.new(usuario, pelicula, 5)
    calificaciones = [calificacion1, calificacion2]

    reporte = ReporteLikesDislikes.crear_para_pelicula(pelicula, calificaciones)

    expect(reporte.contenido).to eq(pelicula)
    expect(reporte.likes).to eq(2)
  end

  it 'deberia contar como dislike las calificaciones de 1 o 2 de una película' do
    otro_usuario = Usuario.new('ana@mail.com', Chat.new(456), 'Ana', 'Gomez')
    tercer_usuario = Usuario.new('pedro@mail.com', Chat.new(789), 'Pedro', 'Diaz')
    calificaciones = [Calificacion.new(usuario, pelicula, 1),
                      Calificacion.new(otro_usuario, pelicula, 2),
                      Calificacion.new(tercer_usuario, pelicula, 3)]

    reporte = ReporteLikesDislikes.crear_para_pelicula(pelicula, calificaciones)

    expect(reporte.dislikes).to eq(2)
  end

  it 'deberia reportar 0 likes si en una serie nadie vió todos los episodios de una temporada' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    episodio1 = Episodio.new('EP001', 1, 'Pilot', 1, Date.new(2020, 1, 1))
    episodio2 = Episodio.new('EP002', 2, 'Red Hair and Silver Tape', 1, Date.new(2020, 1, 1))
    serie.agregar_episodio(episodio1)
    serie.agregar_episodio(episodio2)

    calificacion = Calificacion.new(usuario, episodio1, 4)
    reporte = ReporteLikesDislikes.crear_para_serie(serie, [calificacion])

    expect(reporte.contenido).to eq(serie)
    expect(reporte.likes).to eq(0)
  end

  it 'deberia contar 1 like si una temporada completa tiene promedio redondeado >= 4' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    episodio1 = Episodio.new('EP001', 1, 'Pilot', 1, Date.new(2020, 1, 1))
    episodio2 = Episodio.new('EP002', 2, 'Red Hair and Silver Tape', 1, Date.new(2020, 1, 1))
    serie.agregar_episodio(episodio1)
    serie.agregar_episodio(episodio2)

    calificacion1 = Calificacion.new(usuario, episodio1, 4)
    calificacion2 = Calificacion.new(usuario, episodio2, 3)
    reporte = ReporteLikesDislikes.crear_para_serie(serie, [calificacion1, calificacion2])

    expect(reporte.contenido).to eq(serie)
    expect(reporte.likes).to eq(1)
  end

  it 'deberia contar 1 dislike si una temporada completa tiene promedio redondeado <= 2' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    episodio1 = Episodio.new('EP001', 1, 'Pilot', 1, Date.new(2020, 1, 1))
    episodio2 = Episodio.new('EP002', 2, 'Red Hair and Silver Tape', 1, Date.new(2020, 1, 1))
    serie.agregar_episodio(episodio1)
    serie.agregar_episodio(episodio2)

    calificacion1 = Calificacion.new(usuario, episodio1, 1)
    calificacion2 = Calificacion.new(usuario, episodio2, 3)
    reporte = ReporteLikesDislikes.crear_para_serie(serie, [calificacion1, calificacion2])

    expect(reporte.dislikes).to eq(1)
  end

  it 'deberia contar 1 dislike si se califico el 60% de una miniserie con promedio <= 2' do
    miniserie = Miniserie.new('MINI001', 'Chernobyl', 'Drama', 2019)
    (1..5).each do |numero|
      miniserie.agregar_episodio(Episodio.new("CAP10#{numero}", numero, "Capítulo #{numero}",
                                              nil, Date.new(2020, 1, 1)))
    end
    calificaciones = miniserie.episodios.first(3).map do |episodio|
      Calificacion.new(usuario, episodio, 2)
    end

    reporte = ReporteLikesDislikes.crear_para_miniserie(miniserie, calificaciones)

    expect(reporte.dislikes).to eq(1)
  end
end
