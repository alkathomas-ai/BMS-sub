/// Shared BMS business layer: repository contracts, workflow rules, the mock
/// backend (with seeded fixtures and the scenario director), the proposed
/// REST implementations and cross-app presentation helpers.
library;

export 'src/bootstrap.dart';
export 'src/data/mock/fixtures.dart';
export 'src/data/mock/mock_backend.dart';
export 'src/data/mock/scenario_director.dart';
export 'src/data/remote/remote_repositories.dart';
export 'src/domain/inputs.dart';
export 'src/domain/repositories.dart';
export 'src/domain/work_order_workflow.dart';
export 'src/presentation/appearance_cubit.dart';
