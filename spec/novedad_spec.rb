require 'spec_helper'
require_relative '../dominio/novedad'

describe 'Novedad' do
  it 'deberia mostrar solo el titulo cuando es una pelicula' do
    novedad = Novedad.new('titulo' => 'Inception')

    expect(novedad.to_s).to eq('Inception')
  end

  it 'deberia mostrar episodio, nombre, temporada y serie cuando es un episodio de serie' do
    novedad = Novedad.new('titulo' => 'Dark', 'nombre_episodio' => 'Verdades', 'episodio' => 1, 'temporada' => 2)

    expect(novedad.to_s).to eq('Episodio 1: Verdades - Temporada 2 - Dark')
  end
end
