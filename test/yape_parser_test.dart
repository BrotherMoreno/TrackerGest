import 'package:flutter_test/flutter_test.dart';
import 'package:yape_tracker/models/yape_payment.dart';
import 'package:yape_tracker/services/yape_parser.dart';

void main() {
  test('parsea pago recibido', () {
    const t = '¡Te yapearon!\nJUAN PEREZ M. te envió un pago\nS/ 25.50\n'
        '12 nov. 2026 - 03:45 p. m.\nNro. de operación 12345678';
    final p = YapeParser.parse(t);
    expect(p.amount, 25.5);
    expect(p.name, 'JUAN PEREZ M.');
    expect(p.operation, '12345678');
    expect(p.direction, Direction.received);
    expect(p.dateTime, DateTime(2026, 11, 12, 15, 45));
  });

  test('detecta enviado y monto con miles', () {
    final p = YapeParser.parse('¡Yapeaste!\nS/ 1,250.00\nEnviado a\nMaria Lopez');
    expect(p.direction, Direction.sent);
    expect(p.amount, 1250.0);
    expect(p.name, 'Maria Lopez');
  });

  test('parsea el texto de una notificación', () {
    final p = YapeParser.parse('Yape!\nJUAN PEREZ M. te envió un pago por S/ 25');
    expect(p.amount, 25.0);
    expect(p.name, 'JUAN PEREZ M.');
    expect(p.direction, Direction.received);
  });
}
