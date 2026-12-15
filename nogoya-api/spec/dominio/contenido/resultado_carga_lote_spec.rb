require_relative '../../../dominio/contenido/resultado_carga_lote'

describe 'ResultadoCargaLote' do
  it 'deberia no estar completo cuando no se procesaron todos los contenidos esperados' do
    resultado = ResultadoCargaLote.new(1, 2, [])

    expect(resultado.completo?).to be(false)
  end
end
