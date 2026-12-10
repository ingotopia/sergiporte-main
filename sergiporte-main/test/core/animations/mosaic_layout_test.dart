import 'package:flutter_test/flutter_test.dart';
import 'package:sergiporte/core/animations/mosaic/mosaic_layout.dart';

void main() {
  test('the generator matches the reference sequence used by the preview', () {
    final MinimalStandardRandom random = MinimalStandardRandom(7);
    const List<double> expected = <double>[
      0.0001573450864826749,
      0.5952271438159301,
      0.20946823685380467,
      0.24127893917381665,
      0.7756899136823509,
    ];
    for (final double value in expected) {
      expect(random.nextDouble(), closeTo(value, 1e-15));
    }
  });

  test('the same seed always builds the same mosaic', () {
    final List<MosaicTile> a = buildMosaicTiles(seed: 11);
    final List<MosaicTile> b = buildMosaicTiles(seed: 11);
    expect(a, hasLength(b.length));
    for (int i = 0; i < a.length; i++) {
      expect(a[i].corners, b[i].corners);
      expect(a[i].colourIndex, b[i].colourIndex);
    }
  });

  test('tiles stay near the grid, use the palette and start in order', () {
    const int columns = 6;
    const int rows = 6;
    final List<MosaicTile> tiles = buildMosaicTiles(columns: columns, rows: rows);
    expect(tiles, isNotEmpty);
    for (final MosaicTile tile in tiles) {
      expect(tile.corners, hasLength(4));
      for (final Offset corner in tile.corners) {
        expect(corner.dx, inInclusiveRange(-0.2, columns + 0.2));
        expect(corner.dy, inInclusiveRange(-0.2, rows + 0.2));
      }
      expect(tile.colourIndex, inInclusiveRange(0, 3));
      expect(tile.delay, inInclusiveRange(0.0, 0.68));
    }
  });

  test('the cluster is denser near its top-right anchor', () {
    final List<MosaicTile> tiles = buildMosaicTiles();
    final int nearAnchor = tiles.where((MosaicTile t) => t.centroid.dx > 3 && t.centroid.dy < 3).length;
    final int farFromAnchor = tiles.where((MosaicTile t) => t.centroid.dx < 3 && t.centroid.dy > 3).length;
    expect(nearAnchor, greaterThan(farFromAnchor));
  });
}
