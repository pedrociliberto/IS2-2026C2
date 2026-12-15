require_relative '../../../dominio/reportes/reporte_likes_dislikes'

describe 'ReporteLikesDislikes' do
  let(:pelicula) do
    Pelicula.new('PELI001', 'Inception', 'Ciencia ficción', 2010, Date.new(2020, 1, 1))
  end

  it 'deberia ser igual a otro reporte con el mismo contenido y calificaciones' do
    reporte1 = ReporteLikesDislikes.new(pelicula, 1, 0)
    reporte2 = ReporteLikesDislikes.new(pelicula, 1, 0)

    expect(reporte1).to eq(reporte2)
  end

  it 'deberia conocer el tipo de contenido que reporta' do
    reporte = ReporteLikesDislikes.new(pelicula, 1, 0)
    expect(reporte.tipo_contenido).to eq('pelicula')
  end

  it 'deberia conocer el identificador del contenido que reporta' do
    reporte = ReporteLikesDislikes.new(pelicula, 1, 0)
    expect(reporte.identificador_contenido).to eq('PELI001')
  end

  it 'deberia conocer el título del contenido que reporta' do
    reporte = ReporteLikesDislikes.new(pelicula, 1, 0)
    expect(reporte.titulo_contenido).to eq('Inception')
  end

  it 'deberia contar como like los puntajes de 4 o 5' do
    reporte = ReporteLikesDislikes.crear(pelicula, [4, 5, 3])

    expect(reporte.contenido).to eq(pelicula)
    expect(reporte.likes).to eq(2)
  end

  it 'deberia contar como dislike los puntajes de 1 o 2' do
    reporte = ReporteLikesDislikes.crear(pelicula, [1, 2, 3])

    expect(reporte.dislikes).to eq(2)
  end
end
