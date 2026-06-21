import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../authentication/presentation/controllers/auth_controller.dart';
import 'package:go_router/go_router.dart';

/// Página inicial (placeholder do MVP base).
///
/// A composição completa (resumo da biblioteca, recentes, atalhos) será
/// implementada na etapa de funcionalidades.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(appUserProvider).value;
    final greetingName = user?.firstName.isNotEmpty == true
        ? user!.firstName
        : 'leitor';

    return Scaffold(
      appBar: AppBar(title: const Text(AppConstants.appName)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Olá, $greetingName 👋', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            'O que vamos ler hoje?',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: ListTile(
              leading: const Icon(Icons.search),
              title: const Text('Buscar livros'),
              subtitle: const Text('Encontre seu próximo título'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.go(AppRoutes.search),
            ),
          ),
          const SizedBox(height: 24),
          Text('Resumo', style: theme.textTheme.titleMedium),
          const SizedBox(height: 12),
          const _StatPlaceholder(),
        ],
      ),
    );
  }
}

class _StatPlaceholder extends StatelessWidget {
  const _StatPlaceholder();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              Icons.auto_stories_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              'Você ainda não adicionou nenhum livro.\n'
              'Comece pesquisando seu próximo título.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}
