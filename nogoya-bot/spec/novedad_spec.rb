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

  it 'deberia mostrar episodio, nombre y miniserie sin temporada cuando es un episodio de miniserie' do
    novedad = Novedad.new('titulo' => 'Chernobyl', 'nombre_episodio' => '1:23:45', 'episodio' => 1)

    expect(novedad.to_s).to eq('Episodio 1: 1:23:45 - Chernobyl')
  end
end
