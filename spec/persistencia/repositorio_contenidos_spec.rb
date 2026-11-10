require 'integration_helper'
require_relative '../../dominio/pelicula'
require_relative '../../persistencia/repositorio_contenidos'

describe 'RepositorioContenidos', :integration do
  it 'deberia guardar una película y recuperarla por su identificador' do
    repositorio = RepositorioContenidos.new
    repositorio.save(Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010))

    pelicula = repositorio.buscar_por_identificador('PELI001')

    expect(pelicula).to be_a(Pelicula)
    expect(pelicula).to have_attributes(identificador: 'PELI001', titulo: 'Inception',
                                        genero: 'Ciencia ficción', anio: 2010)
  end
end
