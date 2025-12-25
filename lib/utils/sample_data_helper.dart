import 'package:flutter/material.dart';
import '../models/server.dart';
import '../database/database_helper.dart';

class SampleDataHelper {
  static Future<void> addSampleServers() async {
    final db = DatabaseHelper.instance;
    
    // Check if there are already servers
    final servers = await db.getAllServers();
    if (servers.isNotEmpty) {
      debugPrint('Sample data already exists');
      return;
    }

    final sampleServers = [
      Server(
        name: 'AWS EC2 Production',
        host: '54.23.11.202',
        port: 22,
        username: 'ubuntu',
        password: 'demo123',
        isFavorite: true,
        iconType: 'dns',
        iconColor: 'blue',
        isOnline: true,
        description: 'Servidor de producción principal en AWS',
      ),
      Server(
        name: 'Raspberry Pi Home',
        host: '192.168.0.15',
        port: 22,
        username: 'pi',
        password: 'raspberry',
        isFavorite: true,
        iconType: 'home_iot_device',
        iconColor: 'purple',
        isOnline: true,
        description: 'Servidor doméstico para automatización',
      ),
      Server(
        name: 'Backup Server Legacy',
        host: '10.0.0.5',
        port: 22,
        username: 'root',
        password: 'backup2023',
        isFavorite: false,
        iconType: 'storage',
        iconColor: 'slate',
        isOnline: false,
        description: 'Servidor de respaldos antiguo',
      ),
      Server(
        name: 'DigitalOcean Droplet',
        host: '167.99.201.14',
        port: 22,
        username: 'admin',
        password: 'ocean123',
        isFavorite: false,
        iconType: 'cloud_queue',
        iconColor: 'orange',
        isOnline: true,
        description: 'Droplet para desarrollo y pruebas',
      ),
      Server(
        name: 'Postgres Cluster Master',
        host: '192.168.100.50',
        port: 22,
        username: 'postgres',
        password: 'db_master',
        isFavorite: false,
        iconType: 'database',
        iconColor: 'indigo',
        isOnline: true,
        description: 'Nodo maestro del cluster de PostgreSQL',
      ),
      Server(
        name: 'Development Server',
        host: '192.168.1.100',
        port: 2222,
        username: 'developer',
        password: 'dev123',
        isFavorite: false,
        iconType: 'dns',
        iconColor: 'green',
        isOnline: true,
        description: 'Servidor de desarrollo local',
      ),
    ];

    for (final server in sampleServers) {
      await db.createServer(server);
    }

    debugPrint('Sample data added successfully');
  }
}
