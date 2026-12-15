require 'spec_helper'
require "#{File.dirname(__FILE__)}/../../dominio/estados/fabrica_estados"
require "#{File.dirname(__FILE__)}/../../dominio/estados/estado_calificando"

describe FabricaEstados do
  it 'crea la clase indicada' do
    expect(described_class.estado_para(:calificando)).to be_an_instance_of(EstadoCalificando)
  end
end
