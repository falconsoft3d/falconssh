import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/server_provider.dart';
import '../models/server.dart';
import '../theme/app_theme.dart';
import 'server_detail_screen.dart';
import 'add_edit_server_screen.dart';
import 'ssh_terminal_screen.dart';
import 'command_list_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'scheduled_task_screen.dart';
import '../providers/settings_provider.dart';

class ServerListScreen extends StatefulWidget {
  const ServerListScreen({super.key});

  @override
  State<ServerListScreen> createState() => _ServerListScreenState();
}

class _ServerListScreenState extends State<ServerListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final settings = context.watch<SettingsProvider>();
    
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            _buildAppBar(isDark),
            
            // Search Bar
            _buildSearchBar(isDark),
            
            // Category Bar
            _buildCategoryBar(isDark),
            
            // Server List
            Expanded(
              child: Consumer<ServerProvider>(
                builder: (context, provider, child) {
                  if (provider.isLoading) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (provider.servers.isEmpty) {
                    return _buildEmptyState(isDark);
                  }

                  return _buildServerList(provider, isDark, settings.isPrivateMode);
                },
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddServer(context),
        child: const Icon(Icons.add, size: 28),
      ),
      bottomNavigationBar: _buildBottomNav(isDark),
    );
  }

  Widget _buildAppBar(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: isDark 
            ? AppTheme.backgroundDark.withOpacity(0.95)
            : AppTheme.backgroundLight.withOpacity(0.95),
        border: Border(
          bottom: BorderSide(
            color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              'Mis Servidores',
              style: Theme.of(context).textTheme.displaySmall,
            ),
          ),
          Consumer<ServerProvider>(
            builder: (context, provider, child) => IconButton(
              onPressed: provider.isMassivePinging 
                  ? null 
                  : () => provider.checkAllServersPing(),
              icon: provider.isMassivePinging
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppTheme.primaryColor),
                    )
                  : const Icon(Icons.bolt_outlined),
              tooltip: 'Ping masivo',
              style: IconButton.styleFrom(
                foregroundColor: Colors.orange,
              ),
            ),
          ),
          IconButton(
            onPressed: () => _navigateToSettings(context),
            icon: const Icon(Icons.settings_outlined),
            style: IconButton.styleFrom(
              foregroundColor: isDark 
                  ? AppTheme.textSecondaryDark 
                  : AppTheme.textSecondaryLight,
            ),
          ),
          Consumer<SettingsProvider>(
            builder: (context, settings, child) {
              if (!settings.pinEnabled) return const SizedBox.shrink();
              return IconButton(
                onPressed: () => settings.lock(),
                icon: const Icon(Icons.lock_outline),
                tooltip: 'Bloquear pantalla',
                style: IconButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(bool isDark) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            onChanged: (value) {
              context.read<ServerProvider>().searchServers(value);
            },
            decoration: InputDecoration(
              hintText: 'Buscar por nombre o IP...',
              prefixIcon: Icon(
                Icons.search,
                color: isDark 
                    ? AppTheme.textSecondaryDark 
                    : AppTheme.textSecondaryLight,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        context.read<ServerProvider>().searchServers('');
                      },
                    )
                  : null,
            ),
          ),
        ),
        if (context.watch<ServerProvider>().isMassivePinging)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: LinearProgressIndicator(
              backgroundColor: Colors.transparent,
              minHeight: 2,
            ),
          ),
      ],
    );
  }

  Widget _buildCategoryBar(bool isDark) {
    return Consumer<ServerProvider>(
      builder: (context, provider, child) {
        final categories = provider.categories;
        if (categories.isEmpty) return const SizedBox.shrink();

        return Container(
          height: 50,
          margin: const EdgeInsets.only(bottom: 8),
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length + 1,
            itemBuilder: (context, index) {
              final isAll = index == 0;
              final category = isAll ? null : categories[index - 1];
              final isSelected = provider.selectedCategory == category;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(isAll ? 'Todos' : category!),
                  selected: isSelected,
                  onSelected: (selected) {
                    if (selected) {
                      provider.selectCategory(category);
                    }
                  },
                  selectedColor: AppTheme.primaryColor,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : (isDark ? Colors.white70 : Colors.black87),
                    fontSize: 12,
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildServerList(ServerProvider provider, bool isDark, bool isPrivateMode) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16).copyWith(bottom: 100),
      children: [
        // Favorites Section
        if (provider.favoriteServers.isNotEmpty) ...[
          _buildSectionHeader('Favoritos', isDark),
          const SizedBox(height: 8),
          ...provider.favoriteServers.map((server) => 
            _buildServerCard(server, isDark, isPrivateMode)
          ),
          const SizedBox(height: 24),
        ],
        
        // All Servers Section
        if (provider.allServers.isNotEmpty) ...[
          _buildSectionHeader('Todos', isDark),
          const SizedBox(height: 8),
          ...provider.allServers.map((server) => 
            _buildServerCard(server, isDark, isPrivateMode)
          ),
        ],
      ],
    );
  }

  Widget _buildSectionHeader(String title, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
          color: isDark 
              ? AppTheme.textSecondaryDark 
              : AppTheme.textSecondaryLight,
        ),
      ),
    );
  }

  Widget _buildServerCard(Server server, bool isDark, bool isPrivateMode) {
    final iconColor = AppTheme.iconColors[server.iconColor] ?? AppTheme.iconColors['blue']!;
    final iconBgColor = isDark
        ? (AppTheme.iconBackgroundColorsDark[server.iconColor] ?? 
           AppTheme.iconBackgroundColorsDark['blue']!)
        : (AppTheme.iconBackgroundColors[server.iconColor] ?? 
           AppTheme.iconBackgroundColors['blue']!);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: () => _navigateToDetail(context, server),
          borderRadius: BorderRadius.circular(16),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: isDark 
                    ? const Color(0xFF1F2937) 
                    : const Color(0xFFE2E8F0),
              ),
            ),
            child: Row(
              children: [
                // Icon with status indicator
                Stack(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: iconBgColor.withOpacity(isDark ? 0.2 : 1.0),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        _getIconData(server.iconType),
                        color: iconColor,
                        size: 24,
                      ),
                    ),
                    Positioned(
                      bottom: 2,
                      right: 2,
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: (server.isOnline == true) 
                              ? const Color(0xFF10B981) 
                              : const Color(0xFF94A3B8),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isDark 
                                ? AppTheme.surfaceDark 
                                : AppTheme.surfaceLight,
                            width: 2,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: 16),
                
                // Server info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              server.name,
                              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (server.ramInfo != null || server.diskAvailable != null)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (server.ramInfo != null)
                                  Text(
                                    'RAM: ${server.ramInfo}',
                                    style: const TextStyle(fontSize: 9, color: Colors.grey),
                                  ),
                                if (server.diskAvailable != null)
                                  Text(
                                    'Libre: ${server.diskAvailable}',
                                    style: const TextStyle(fontSize: 9, color: Colors.grey),
                                  ),
                              ],
                            ),
                        ],
                      ),
                      if (server.category != null && server.category!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              server.category!.toUpperCase(),
                              style: const TextStyle(
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            isPrivateMode && server.host.isNotEmpty
                                ? server.host.substring(0, server.host.length > 3 ? 3 : 1).padRight(server.host.length, '*')
                                : server.host,
                            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontFamily: 'monospace',
                            ),
                          ),
                          Container(
                            width: 4,
                            height: 4,
                            margin: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: isDark 
                                  ? const Color(0xFF475569) 
                                  : const Color(0xFFCBD5E1),
                              shape: BoxShape.circle,
                            ),
                          ),
                          Text(
                            server.username,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                
                // Connect button
                InkWell(
                  onTap: () => _connectToServer(context, server),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: (server.isOnline == true)
                          ? AppTheme.primaryColor.withOpacity(0.1)
                          : (isDark 
                              ? const Color(0xFF1E293B) 
                              : const Color(0xFFF1F5F9)),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.terminal,
                      size: 20,
                      color: (server.isOnline == true)
                          ? AppTheme.primaryColor
                          : (isDark 
                              ? const Color(0xFF64748B) 
                              : const Color(0xFF94A3B8)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.dns_outlined,
            size: 80,
            color: isDark 
                ? AppTheme.textSecondaryDark 
                : AppTheme.textSecondaryLight,
          ),
          const SizedBox(height: 16),
          Text(
            'No hay servidores',
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
              color: isDark 
                  ? AppTheme.textSecondaryDark 
                  : AppTheme.textSecondaryLight,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Agrega tu primer servidor',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: isDark 
                  ? AppTheme.textSecondaryDark 
                  : AppTheme.textSecondaryLight,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNav(bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.surfaceDark : AppTheme.surfaceLight,
        border: Border(
          top: BorderSide(
            color: isDark ? const Color(0xFF1F2937) : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildNavItem(Icons.dns, 'Servidores', true, isDark, onTap: () {}),
              _buildNavItem(Icons.code, 'Comandos', false, isDark, onTap: () => _navigateToCommands(context)),
              _buildNavItem(Icons.schedule, 'Tareas', false, isDark, onTap: () => _navigateToScheduledTasks(context)),
              _buildNavItem(Icons.history, 'Historial', false, isDark, onTap: () => _navigateToHistory(context)),
              _buildNavItem(Icons.settings_outlined, 'Ajustes', false, isDark, onTap: () => _navigateToSettings(context)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, bool isActive, bool isDark, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive 
                ? AppTheme.primaryColor 
                : (isDark 
                    ? AppTheme.textSecondaryDark 
                    : AppTheme.textSecondaryLight),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: isActive 
                  ? AppTheme.primaryColor 
                  : (isDark 
                      ? AppTheme.textSecondaryDark 
                      : AppTheme.textSecondaryLight),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getIconData(String iconType) {
    switch (iconType) {
      case 'dns':
        return Icons.dns;
      case 'home_iot_device':
        return Icons.router;
      case 'storage':
        return Icons.storage;
      case 'cloud_queue':
        return Icons.cloud_queue;
      case 'database':
        return Icons.storage;
      default:
        return Icons.dns;
    }
  }

  void _navigateToDetail(BuildContext context, Server server) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ServerDetailScreen(server: server),
      ),
    );
  }

  void _navigateToAddServer(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AddEditServerScreen(),
      ),
    );
  }

  void _connectToServer(BuildContext context, Server server) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SSHTerminalScreen(server: server),
      ),
    );
  }

  void _navigateToCommands(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const CommandListScreen(),
      ),
    );
  }

  void _navigateToHistory(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const HistoryScreen(),
      ),
    );
  }

  void _navigateToScheduledTasks(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const ScheduledTaskScreen(),
      ),
    );
  }

  void _navigateToSettings(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const SettingsScreen(),
      ),
    );
  }
}
