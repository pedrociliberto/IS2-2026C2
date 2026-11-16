require 'date'
require_relative '../../conectores/proveedor_fecha/proveedor_fecha'

describe 'ProveedorFecha' do
  it 'deberia devolver la fecha de hoy' do
    expect(ProveedorFecha.new.hoy).to eq(Date.today)
  end
end
