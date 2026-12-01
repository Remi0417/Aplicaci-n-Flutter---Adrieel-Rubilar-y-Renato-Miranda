import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:aplicacion_arduino/main.dart';
import 'package:aplicacion_arduino/models/light_data.dart';
import 'package:aplicacion_arduino/services/mqtt_service.dart';

void main() {
  group('LightData parsing & classification', () {
    test('parses valid Arduino JSON payload across all thresholds', () {
      final dark = LightData.fromMqttPayload(
        '{"luz":120,"estado":"OSCURO"}',
        topic: MqttService.topic,
      );
      expect(dark.luz, 120);
      expect(dark.level, LightLevel.oscuro);
      expect(dark.estado, 'OSCURO');

      final dim = LightData.fromMqttPayload(
        '{"luz":500,"estado":"TENUE"}',
        topic: MqttService.topic,
      );
      expect(dim.luz, 500);
      expect(dim.level, LightLevel.tenue);
      expect(dim.estado, 'TENUE');

      final bright = LightData.fromMqttPayload(
        '{"luz":890,"estado":"BRILLANTE"}',
        topic: MqttService.topic,
      );
      expect(bright.luz, 890);
      expect(bright.level, LightLevel.brillante);
      expect(bright.estado, 'BRILLANTE');
    });

    test('derives classification from luz when estado is omitted', () {
      expect(
        LightData.fromMqttPayload('{"luz":300}', topic: 'inacap/luz').estado,
        'OSCURO',
      );
      expect(
        LightData.fromMqttPayload('{"luz":301}', topic: 'inacap/luz').estado,
        'TENUE',
      );
      expect(
        LightData.fromMqttPayload('{"luz":700}', topic: 'inacap/luz').estado,
        'TENUE',
      );
      expect(
        LightData.fromMqttPayload('{"luz":701}', topic: 'inacap/luz').estado,
        'BRILLANTE',
      );
    });

    test('handles trailing null bytes and whitespace from Arduino buffers', () {
      final parsed = LightData.fromMqttPayload(
        '  {"luz": 640, "estado": "TENUE"} \r\n\u0000',
        topic: 'inacap/luz',
      );
      expect(parsed.luz, 640);
      expect(parsed.estado, 'TENUE');
    });

    test('throws FormatException on invalid JSON or missing luz', () {
      expect(
        () => LightData.fromMqttPayload('{bad json', topic: 'inacap/luz'),
        throwsFormatException,
      );
      expect(
        () => LightData.fromMqttPayload('[1,2,3]', topic: 'inacap/luz'),
        throwsFormatException,
      );
      expect(
        () => LightData.fromMqttPayload(
          '{"estado":"TENUE"}',
          topic: 'inacap/luz',
        ),
        throwsFormatException,
      );
    });
  });

  group('MqttService state & history management', () {
    test('caps history to 50 items and ignores invalid JSON safely', () {
      final service = MqttService();
      addTearDown(service.dispose);

      expect(service.clientId, startsWith('lumen_iot_'));
      expect(service.currentData, isNull);
      expect(service.messageCount, 0);

      for (int i = 0; i < 60; i++) {
        service.processMessagePayload('{"luz":${i * 10},"estado":"OSCURO"}');
      }

      expect(service.messageCount, 60);
      expect(service.history.length, 50);
      expect(service.history.first.luz, 590);
      expect(service.currentData?.luz, 590);

      service.processMessagePayload('not-valid-json');
      expect(service.messageCount, 60);
      expect(service.lastPayloadWarning, isNotNull);
    });
  });

  testWidgets('Dashboard shows waiting state and updates on live message', (
    WidgetTester tester,
  ) async {
    final service = MqttService(clientId: 'test_client_1');

    await tester.pumpWidget(
      LumenIoTApp(mqttService: service, autoConnect: false),
    );

    expect(find.text('LUMEN IoT'), findsOneWidget);
    expect(find.text('Esperando datos del sensor...'), findsOneWidget);
    expect(find.text('Desconectado'), findsOneWidget);

    service.processMessagePayload(
      '{"luz":500,"estado":"TENUE"}',
      timestamp: DateTime(2026, 12, 1, 14, 30, 5),
    );
    await tester.pumpAndSettle();

    expect(find.text('500'), findsOneWidget);
    expect(find.text('TENUE'), findsWidgets);
    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.history_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Historial de lecturas'), findsOneWidget);
    expect(find.text('1 / 50'), findsOneWidget);
    expect(find.text('inacap/luz'), findsWidgets);
  });
}
