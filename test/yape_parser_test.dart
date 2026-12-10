import 'package:flutter_test/flutter_test.dart';
import 'package:yape_tracker/models/yape_payment.dart';
import 'package:yape_tracker/services/yape_parser.dart';

void main() {
  test('captura real: s/ minúscula, hora del celular arriba y operación suelta', () {
    const t = '21:40 G\n¡Te Yapearon!\n:\ns/ 20\nBNAC - Rebeca Moreno\n'
        '04 dic. 2026 |9 07:48 a. m.\nDATOS DE LA TRANSACCIÓN\nDestino\nNro. de operación\n'
        'Pka\nMás en Yape Nuevo\nNecesito ayuda\nCompartir\nX\nYape\n13263\n2 PIZZAS\nMEDIANAS\nConoce más >';
    final p = YapeParser.parse(t);
    expect(p.amount, 20);
    expect(p.name, 'Rebeca Moreno');
    expect(p.dateTime, DateTime(2026, 12, 4, 7, 48)); // NO 21:40
    expect(p.operation, '13263');
    expect(p.direction, Direction.received);
  });

  test('parsea pago recibido con a. m./p. m.', () {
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

  test('variantes de OCR: S/20 pegado y hora de 24 h junto a la fecha', () {
    final a = YapeParser.parse('¡Te Yapearon!\nS/20\nCarlos Ruiz\n09 dic. 2026 | 10:05 p. m.');
    expect(a.amount, 20);
    expect(a.name, 'Carlos Ruiz');
    expect(a.dateTime.hour, 22);
    final b = YapeParser.parse('Te yaparon\n5/ 35\nAna Torres\n01/12/2026 18:20');
    expect(b.amount, 35);
    expect(b.dateTime, DateTime(2026, 12, 1, 18, 20));
  });
}
