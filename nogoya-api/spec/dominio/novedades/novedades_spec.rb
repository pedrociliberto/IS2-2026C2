require_relative '../../../dominio/novedades/novedades'

describe 'Novedades' do
  it 'deberia exigir que las subclases definan sus candidatas' do
    expect { Novedades.new([]).obtener }.to raise_error(NotImplementedError)
  end
end
