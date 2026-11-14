require_relative '../../../dominio/reportes/reporte_likes'

describe 'ReporteLikes' do
  let(:usuario) { Usuario.new('juan@mail.com', Chat.new(123), 'Juan', 'Perez') }
  let(:pelicula) { Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010) }

  it 'deberia ser igual a otro reporte de likes con el mismo contenido y calificaciones' do
    calificacion = Calificacion.new(usuario, pelicula, 5)
    reporte1 = ReporteLikes.new(pelicula, [calificacion])
    reporte2 = ReporteLikes.new(pelicula, [calificacion])

    expect(reporte1).to eq(reporte2)
  end
end
