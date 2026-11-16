require_relative '../../../dominio/reportes/reporte_likes'

describe 'ReporteLikes' do
  let(:usuario) { Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez') }
  let(:pelicula) do
    Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
  end

  it 'deberia ser igual a otro reporte de likes con el mismo contenido y calificaciones' do
    reporte1 = ReporteLikes.new(pelicula, 1)
    reporte2 = ReporteLikes.new(pelicula, 1)

    expect(reporte1).to eq(reporte2)
  end

  it 'deberia conocer el tipo de contenido que reporta' do
    reporte = ReporteLikes.new(pelicula, 1)
    expect(reporte.tipo_contenido).to eq('pelicula')
  end

  it 'deberia conocer el identificador del contenido que reporta' do
    reporte = ReporteLikes.new(pelicula, 1)
    expect(reporte.identificador_contenido).to eq('PELI001')
  end

  it 'deberia conocer el título del contenido que reporta' do
    reporte = ReporteLikes.new(pelicula, 1)
    expect(reporte.titulo_contenido).to eq('Inception')
  end

  it 'deberia crear un reporte de likes para una película con las calificaciones dadas' do
    calificacion1 = Calificacion.new(usuario, pelicula, 4)
    calificacion2 = Calificacion.new(usuario, pelicula, 5)
    calificaciones = [calificacion1, calificacion2]

    reporte = ReporteLikes.crear_para_pelicula(pelicula, calificaciones)

    expect(reporte.contenido).to eq(pelicula)
    expect(reporte.likes).to eq(2)
  end

  it 'deberia reportar 0 likes si en una serie nadie vió todos los episodios de una temporada' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    episodio1 = Episodio.new('EP001', 1, 'Pilot', 1, Date.new(2020, 1, 1))
    episodio2 = Episodio.new('EP002', 2, 'Red Hair and Silver Tape', 1, Date.new(2020, 1, 1))
    serie.agregar_episodio(episodio1)
    serie.agregar_episodio(episodio2)

    calificacion = Calificacion.new(usuario, episodio1, 4)
    reporte = ReporteLikes.crear_para_serie(serie, [calificacion])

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
    reporte = ReporteLikes.crear_para_serie(serie, [calificacion1, calificacion2])

    expect(reporte.contenido).to eq(serie)
    expect(reporte.likes).to eq(1)
  end
end
