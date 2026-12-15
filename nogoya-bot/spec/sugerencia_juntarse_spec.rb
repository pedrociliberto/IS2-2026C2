require 'spec_helper'
require_relative '../dominio/sugerencia_juntarse'

describe 'SugerenciaJuntarse' do
  it 'deberia indicar que no hay sugerencia cuando no tiene titulo' do
    sugerencia = SugerenciaJuntarse.new(nil, false)

    expect(sugerencia.hay_sugerencia?).to be(false)
  end

  it 'deberia indicar que el otro usuario no vio contenido' do
    sugerencia = SugerenciaJuntarse.new('Toy Story', false)

    expect(sugerencia.otro_usuario_vio_contenido?).to be(false)
  end
end
