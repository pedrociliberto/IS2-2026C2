require 'spec_helper'
require_relative '../../../dominio/sugerencias/resultado_sugerencia_juntarse'
require_relative '../../../dominio/contenido/pelicula'

describe 'ResultadoSugerenciaJuntarse' do
  let(:pelicula) { Pelicula.new('PELI001', 'El Padrino', 'Drama', 1972, Date.new(2020, 1, 1)) }

  it 'deberia guardar la pelicula y si el usuario vio contenido' do
    resultado = ResultadoSugerenciaJuntarse.new(pelicula, true)

    expect(resultado.pelicula).to eq(pelicula)
    expect(resultado.vio_contenido).to be(true)
  end

  it 'deberia ser igual a otro resultado con la misma pelicula y vio_contenido' do
    resultado1 = ResultadoSugerenciaJuntarse.new(pelicula, false)
    resultado2 = ResultadoSugerenciaJuntarse.new(pelicula, false)

    expect(resultado1).to eq(resultado2)
  end

  it 'deberia ser distinto si cambia la pelicula o vio_contenido' do
    otra_pelicula = Pelicula.new('PELI002', 'Toy Story', 'Comedia', 1995, Date.new(2020, 1, 1))
    resultado_base = ResultadoSugerenciaJuntarse.new(pelicula, true)

    expect(resultado_base).not_to eq(ResultadoSugerenciaJuntarse.new(otra_pelicula, true))
    expect(resultado_base).not_to eq(ResultadoSugerenciaJuntarse.new(pelicula, false))
  end
end
