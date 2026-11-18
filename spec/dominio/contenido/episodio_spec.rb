require_relative '../../../dominio/contenido/contenido_episodico/episodio'
require_relative '../../../dominio/contenido/contenido_episodico/datos_episodio'
require_relative '../../../dominio/contenido/contenido_episodico/serie'
require_relative '../../../dominio/contenido/contenido_episodico/miniserie'
require_relative '../../../dominio/contenido/pelicula'
require_relative '../../../dominio/errores/errores_contenido'
require_relative '../../doubles/repositorio_contenidos_mock'

describe 'Episodio' do
  it 'deberia crearse con su identificador, número, nombre, temporada y fecha de carga' do
    episodio = Episodio.new('EP003', 3, 'Red Tide', 1, Date.new(2020, 1, 1))

    expect(episodio).to have_attributes(identificador: 'EP003', numero: 3, nombre: 'Red Tide',
                                        temporada: 1, fecha_carga: Date.new(2020, 1, 1))
  end

  it 'deberia poder crearse sin temporada para una miniserie' do
    episodio = Episodio.new('MEP004', 4, 'Medio juego', nil, Date.new(2020, 1, 1))

    expect(episodio.temporada).to be_nil
  end

  it 'deberia levantar un error al crearse si su identificador ya está en uso' do
    repositorio_contenidos = RepositorioContenidosMock.new
    repositorio_contenidos.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010,
                                             Date.new(2020, 1, 1)))

    expect do
      Episodio.crear_para(DatosEpisodio.new('PELI001', 1, 'Pilot', 1), Date.new(2020, 1, 1),
                          repositorio_contenidos)
    end.to raise_error(EpisodioYaRegistradoError)
  end

  it 'deberia levantar un error al crearse si su identificador no es válido' do
    repositorio_contenidos = RepositorioContenidosMock.new

    expect do
      Episodio.crear_para(DatosEpisodio.new('EP#001', 1, 'Pilot', 1), Date.new(2020, 1, 1),
                          repositorio_contenidos)
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia levantar un error al crearse si le faltan campos obligatorios' do
    repositorio_contenidos = RepositorioContenidosMock.new

    expect do
      Episodio.crear_para(DatosEpisodio.new('EP002', 2, '', 1), Date.new(2020, 1, 1),
                          repositorio_contenidos)
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'deberia ser individualmente visualizable' do
    episodio = Episodio.new('EP003', 3, 'Red Tide', 1, Date.new(2020, 1, 1))

    expect(episodio.es_individualmente_visualizable?).to be true
  end

  it 'deberia retornar el título completo del episodio de una serie' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    episodio = Episodio.new('EP003', 3, 'Red Tide', 1, Date.new(2020, 1, 1))
    serie.agregar_episodio(episodio)

    expect(episodio.titulo).to eq('Episodio 3: Red Tide - Temporada 1 - El Mentalista')
  end

  it 'deberia retornar el título del episodio de una miniserie sin temporada' do
    miniserie = Miniserie.new('MIN001', 'Chernobyl', 'Drama', 2019)
    episodio = Episodio.new('MEP001', 1, '1:23:45', nil, Date.new(2020, 1, 1))
    miniserie.agregar_episodio(episodio)

    expect(episodio.titulo).to eq('Episodio 1: 1:23:45 - Chernobyl')
  end
end
