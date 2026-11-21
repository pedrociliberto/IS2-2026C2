require_relative '../../../dominio/contenido/pelicula'
require_relative '../../../dominio/contenido/datos_contenido'
require_relative '../../../dominio/errores/errores_contenido'
require_relative '../../doubles/repositorio_contenidos_mock'
require_relative '../../../dominio/reportes/reporte_likes_dislikes'
require_relative '../../../dominio/usuario'
require_relative '../../../dominio/calificacion'
require_relative '../../doubles/repositorio_calificaciones_mock'

describe 'Pelicula' do
  it 'deberia crearse con su identificador, título, género, año y fecha de carga' do
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))

    expect(pelicula).to have_attributes(identificador: 'PELI001', titulo: 'Inception',
                                        genero: 'Ciencia ficción', anio: 2010,
                                        fecha_carga: Date.new(2020, 1, 1))
  end

  it 'deberia ser de tipo pelicula' do
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))

    expect(pelicula.tipo).to eq('pelicula')
  end

  it 'deberia poder registrar su identificador externo y su resumen' do
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
    resumen = 'Un ladrón que roba secretos a través de los sueños'

    pelicula.id_externo = 'tt1375666'
    pelicula.resumen = resumen

    expect(pelicula).to have_attributes(id_externo: 'tt1375666', resumen:)
  end

  it 'deberia levantar un error al intentar crearse si ya existe otra con el mismo identificador' do
    repositorio_contenidos = RepositorioContenidosMock.new
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2020, 1, 1)))
    expect do
      Pelicula.crear_para(DatosContenido.new('PELI001', 'Inception', 'Ciencia ficción', 2010),
                          Date.new(2020, 1, 1), repositorio_contenidos)
    end.to raise_error(PeliculaYaRegistradaError)
  end

  it 'deberia levantar un error al intentar crearse si el identificador es inválido' do
    repositorio_contenidos = RepositorioContenidosMock.new
    expect do
      Pelicula.crear_para(DatosContenido.new('PELI-001', 'Inception', 'Ciencia ficción', 2010),
                          Date.new(2020, 1, 1), repositorio_contenidos)
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia levantar un error al intentar crearse sin campos obligatorios' do
    expect do
      Pelicula.crear_para(DatosContenido.new('PELI002', '', 'Ciencia ficción', 2010),
                          Date.new(2020, 1, 1), RepositorioContenidosMock.new)
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'deberia levantar un error al intentar crearse con año que no es un número' do
    expect do
      Pelicula.crear_para(
        DatosContenido.new('PELI003', 'Inception', 'Ciencia ficción', 'dos mil diez'),
        Date.new(2020, 1, 1), RepositorioContenidosMock.new
      )
    end.to raise_error(AnioInvalidoError)
  end

  it 'deberia ser individualmente visualizable' do
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))

    expect(pelicula.es_individualmente_visualizable?).to be true
  end

  it 'deberia poder reportar la cantidad de likes que tiene' do
    repositorio_calificaciones = RepositorioCalificacionesMock.new
    usuario = Usuario.new('juan@mail.com', 123, 'Juan', 'Perez')
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
    calificacion = Calificacion.new(usuario, pelicula, 5)
    repositorio_calificaciones.save(calificacion)

    reporte_esperado = ReporteLikesDislikes.new(pelicula, 1, 0)
    expect(pelicula.reportar_likes_dislikes(repositorio_calificaciones)).to eq(reporte_esperado)
  end

  it 'deberia llamarse igual a un nombre sin distinguir mayusculas y minusculas' do
    pelicula = Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))

    expect(pelicula.se_llama_case_insensitive?('iNcEpTiOn')).to be(true)
  end
end
