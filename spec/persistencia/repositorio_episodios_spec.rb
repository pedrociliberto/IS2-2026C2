require 'integration_helper'
require_relative '../../dominio/contenido/contenido_episodico/serie'
require_relative '../../dominio/contenido/contenido_episodico/episodio'
require_relative '../../persistencia/repositorio_contenidos'
require_relative '../../persistencia/repositorio_episodios'

describe 'RepositorioEpisodios', :integration do
  let(:repositorio_episodios) { RepositorioEpisodios.new }
  let(:repositorio_contenidos) { RepositorioContenidos.new }

  it 'deberia guardar los episodios de un contenido y recuperarlos' do
    serie = repositorio_contenidos.save(Serie.new('SER001', 'El Mentalista', 'Policial', 2008))
    episodio = Episodio.new('EP003', 3, 'Red Tide', 1, Date.new(2020, 1, 1))
    episodio.contenido_id = serie.id
    repositorio_episodios.save(episodio)

    episodios = repositorio_episodios.episodios_de(serie)

    expect(episodios.size).to eq(1)
    expect(episodios.first).to be_a(Episodio)
    expect(episodios.first).to have_attributes(identificador: 'EP003', numero: 3,
                                               nombre: 'Red Tide', temporada: 1,
                                               fecha_carga: Date.new(2020, 1, 1),
                                               contenido_id: serie.id)
  end

  it 'deberia recuperar solo los episodios de ese contenido' do
    mentalista = repositorio_contenidos.save(Serie.new('SER001', 'El Mentalista', 'Policial', 2008))
    dark = repositorio_contenidos.save(Serie.new('SER002', 'Dark', 'Ciencia ficción', 2017))
    ep_mentalista = Episodio.new('EP003', 3, 'Red Tide', 1, Date.new(2020, 1, 1))
    ep_mentalista.contenido_id = mentalista.id
    repositorio_episodios.save(ep_mentalista)
    ep_dark = Episodio.new('DK001', 1, 'Secretos', 1, Date.new(2020, 1, 1))
    ep_dark.contenido_id = dark.id
    repositorio_episodios.save(ep_dark)

    episodios = repositorio_episodios.episodios_de(mentalista)

    expect(episodios.map(&:identificador)).to eq(['EP003'])
  end

  it 'deberia indicar si existe un episodio con un identificador' do
    serie = repositorio_contenidos.save(Serie.new('SER001', 'El Mentalista', 'Policial', 2008))
    episodio = Episodio.new('EP003', 3, 'Red Tide', 1, Date.new(2020, 1, 1))
    episodio.contenido_id = serie.id
    repositorio_episodios.save(episodio)

    expect(repositorio_episodios.existe?('EP003')).to be(true)
    expect(repositorio_episodios.existe?('EP999')).to be(false)
  end

  it 'deberia buscar un episodio por su identificador' do
    serie = Serie.new('SER001', 'El Mentalista', 'Policial', 2008)
    episodio_nuevo = Episodio.new('EP003', 3, 'Red Tide', 1, Date.new(2020, 1, 1))
    serie.agregar_episodio(episodio_nuevo)
    repositorio_contenidos.save(serie)

    episodio = repositorio_episodios.buscar_por_identificador('EP003')

    expect(episodio).to be_a(Episodio)
    expect(episodio).to have_attributes(identificador: 'EP003', numero: 3, nombre: 'Red Tide',
                                        temporada: 1)
    expect(episodio.titulo_completo).to eq('Episodio 3: Red Tide - Temporada 1 - El Mentalista')
  end
end
