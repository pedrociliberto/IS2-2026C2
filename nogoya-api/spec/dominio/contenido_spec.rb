require_relative '../../dominio/contenido/contenido'
require_relative '../../dominio/contenido/contenido_catalogo'
require_relative '../../dominio/errores/errores_contenido'
require_relative '../doubles/repositorio_contenidos_mock'

describe 'Contenido' do
  it 'deberia crearse con su identificador' do
    contenido = Contenido.new('CONT001')

    expect(contenido.identificador).to eq('CONT001')
  end

  it 'deberia levantar un error al intentar crearse si el identificador es inválido' do
    expect do
      Contenido.new('CONT-001')
    end.to raise_error(IdentificadorInvalidoError)
  end
end

describe 'ContenidoCatalogo' do
  it 'deberia crearse con su identificador, título, género y año' do
    contenido = ContenidoCatalogo.new('CONT001', 'Inception', 'Ciencia ficción', 2010)

    expect(contenido).to have_attributes(identificador: 'CONT001', titulo: 'Inception',
                                         genero: 'Ciencia ficción', anio: 2010)
  end

  it 'deberia levantar un error al intentar crearse si el identificador es inválido' do
    expect do
      ContenidoCatalogo.new('CONT-001', 'Inception', 'Ciencia ficción', 2010)
    end.to raise_error(IdentificadorInvalidoError)
  end

  it 'deberia levantar un error al intentar crearse sin campos obligatorios' do
    expect do
      ContenidoCatalogo.new('CONT002', '', 'Ciencia ficción', 2010)
    end.to raise_error(DatosObligatoriosFaltantesError)
  end

  it 'deberia levantar un error al intentar crearse con año que no es un número' do
    expect do
      ContenidoCatalogo.new('CONT003', 'Inception', 'Ciencia ficción', 'dos mil diez')
    end.to raise_error(AnioInvalidoError)
  end
end
