import 'package:get_it/get_it.dart';

import 'config/dio/dio_config.dart';
import 'config/local_storage/app_local_prefs.dart';
import 'core/const/app_const.dart';
import 'core/image_video_picker/image_video_picker.dart';
import 'feature/auth/forgot_password/data/forgot_password_repository_impl.dart';
import 'feature/auth/forgot_password/data/forgot_password_data_source.dart';
import 'feature/auth/forgot_password/presentor/forgot_password_repository.dart';
import 'feature/auth/forgot_password/presentor/forgot_password_riverpod.dart';
import 'feature/auth/login/data/login_data_source.dart';
import 'feature/auth/login/data/login_local_data_source.dart';
import 'feature/auth/login/data/login_repository_impl.dart';
import 'feature/auth/login/presentor/login_repository.dart';
import 'feature/auth/set_password/data/set_password_data_source.dart';
import 'feature/auth/set_password/data/set_password_repository_impl.dart';
import 'feature/auth/set_password/presentor/set_password_repository.dart';
import 'feature/auth/set_password/presentor/set_password_riverpod.dart';
import 'feature/auth/signUp/data/sign_up_data_source.dart';
import 'feature/auth/signUp/data/sign_up_repository_impl.dart';
import 'feature/auth/signUp/presentor/sign_up_repository.dart';
import 'feature/auth/signUp/presentor/sign_up_riverpod.dart';
import 'feature/auth/login/presentor/login_riverpod.dart';
import 'feature/auth/verify_otp/data/verify_otp_data_source.dart';
import 'feature/auth/verify_otp/data/verify_otp_repository_impl.dart';
import 'feature/auth/verify_otp/presentor/verify_otp_repository.dart';
import 'feature/auth/verify_otp/presentor/verify_otp_riverpod.dart';
import 'feature/execution/project/data/project_data_source.dart';
import 'feature/execution/project/data/project_local_data_source.dart';
import 'feature/execution/project/data/project_repository_impl.dart';
import 'feature/execution/project/presentor/execution_project_repository.dart';
import 'feature/execution/project/presentor/execution_project_riverpod.dart';
import 'feature/execution/room/data/execution_room_data_source.dart';
import 'feature/execution/room/data/execution_room_local_data_source.dart';
import 'feature/execution/room/data/execution_room_repository_impl.dart';
import 'feature/execution/room/presentor/execution_room_repository.dart';
import 'feature/execution/room/presentor/execution_room_riverpod.dart';
import 'feature/execution/wall/data/execution_wall_data_source.dart';
import 'feature/execution/wall/data/execution_wall_local_data_source.dart';
import 'feature/execution/wall/data/execution_wall_repository_impl.dart';
import 'feature/execution/wall/presentor/execution_wall_repository.dart';
import 'feature/execution/wall/presentor/execution_wall_riverpod.dart';
import 'feature/home/data/home_data_source.dart';
import 'feature/home/data/home_local_data_source.dart';
import 'feature/home/data/home_repository_impl.dart';
import 'feature/home/presentor/home_repository.dart';
import 'feature/home/presentor/home_riverpod.dart';
import 'feature/language/presentor/language_riverpod.dart';
import 'feature/other/project/data/other_data_source.dart';
import 'feature/other/project/data/other_local_data_source.dart';
import 'feature/other/project/data/other_repository_impl.dart';
import 'feature/other/project/presentor/other_project_repository.dart';
import 'feature/other/project/presentor/other_project_riverpod.dart';
import 'feature/other/room/data/other_room_data_source.dart';
import 'feature/other/room/data/other_room_local_data_source.dart';
import 'feature/other/room/data/other_room_repository_impl.dart';
import 'feature/other/room/presentor/other_room_repository.dart';
import 'feature/other/room/presentor/other_room_riverpod.dart';
import 'feature/other/wall/data/other_wall_local_data_source.dart';
import 'feature/other/wall/data/other_wall_repository_impl.dart';
import 'feature/other/wall/presentor/other_wall_repository.dart';
import 'feature/other/wall/presentor/other_wall_riverpod.dart';
import 'feature/post_recce/project/data/project_data_source.dart';
import 'feature/post_recce/project/data/project_local_data_source.dart';
import 'feature/post_recce/project/data/project_repository_impl.dart';
import 'feature/post_recce/project/presentor/post_recce_project_repository.dart';
import 'feature/post_recce/project/presentor/post_recce_project_riverpod.dart';
import 'feature/post_recce/room/data/post_recce_room_data_source.dart';
import 'feature/post_recce/room/data/post_recce_room_local_data_source.dart';
import 'feature/post_recce/room/data/post_recce_room_repository_impl.dart';
import 'feature/post_recce/room/presentor/post_recce_room_repository.dart';
import 'feature/post_recce/room/presentor/post_recce_room_riverpod.dart';
import 'feature/post_recce/wall/data/post_recce_wall_local_data_source.dart';
import 'feature/post_recce/wall/data/post_recce_wall_repository_impl.dart';
import 'feature/post_recce/wall/presentor/post_recce_wall_repository.dart';
import 'feature/post_recce/wall/presentor/post_recce_wall_riverpod.dart';
import 'feature/pre-recce/project/data/project_data_source.dart';
import 'feature/pre-recce/project/data/project_local_data_source.dart';
import 'feature/pre-recce/project/data/project_repository_impl.dart';
import 'feature/pre-recce/project/presentor/project_repository.dart';
import 'feature/pre-recce/project/presentor/project_riverpod.dart';
import 'feature/pre-recce/room/data/room_data_source.dart';
import 'feature/pre-recce/room/data/room_local_data_source.dart';
import 'feature/pre-recce/room/data/room_repository_impl.dart';
import 'feature/pre-recce/room/presentor/room_repository.dart';
import 'feature/pre-recce/room/presentor/room_riverpod.dart';
import 'feature/pre-recce/wall/data/wall_local_data_source.dart';
import 'feature/pre-recce/wall/data/wall_repository_impl.dart';
import 'feature/pre-recce/wall/presentor/wall_repository.dart';
import 'feature/pre-recce/wall/presentor/wall_riverpod.dart';
import 'feature/raise_issue/data/raise_issue_data_source.dart';
import 'feature/raise_issue/data/raise_issue_local_data_source.dart';
import 'feature/raise_issue/data/raise_issue_repository_impl.dart';
import 'feature/raise_issue/presentor/raise_issue_repository.dart';
import 'feature/raise_issue/presentor/raise_issue_riverpod.dart';
import 'feature/splash_screen/presentor/splash_riverpod.dart';
import 'feature/stock_module/data/stock_module_data_source.dart';
import 'feature/stock_module/data/stock_module_repository_impl.dart';
import 'feature/stock_module/presentor/stock_module_repository.dart';
import 'feature/stock_module/presentor/stock_module_riverpod.dart';

final sl = GetIt.instance;

Future<void> init() async {
  // State Management
  /// Always use registerFactory for any state management registration.
  sl.registerFactory(() => LoginStateNotifier(repository: sl()));
  sl.registerFactory(
    () => RaiseIssueStateNotifier(repository: sl(), picker: sl()),
  );
  sl.registerFactory(() => StockModuleStateNotifier(repository: sl()));

  sl.registerFactory(() => SignUpStateNotifier(repository: sl(), picker: sl()));
  sl.registerFactory(() => ForgotPasswordStateNotifier(repository: sl()));
  sl.registerFactory(() => SetPasswordStateNotifier(repository: sl()));
  sl.registerFactory(
    () => VerfiyOtpStateNotifier(repository: sl(), forgotRepository: sl()),
  );
  sl.registerFactory(
    () => ProjectStateNotifier(
      repository: sl(),
      roomRepository: sl(),
      picker: sl(),
    ),
  );
  sl.registerFactory(
    () => RoomStateNotifier(
      repository: sl(),
      wallRepository: sl(),
      projectRepository: sl(),
      picker: sl(),
    ),
  );
  sl.registerFactory(() => WallStateNotifier(repository: sl(), picker: sl()));
  sl.registerFactory(
    () => SplashStateNotifier(userDBPref: sl(instanceName: userBox)),
  );
  sl.registerFactory(
    () => LanguageStateNotifier(userDBPref: sl(instanceName: userBox)),
  );

  sl.registerFactory(() => HomeStateNotifier(repository: sl()));
  sl.registerFactory(
    () => ExecutionProjectStateNotifier(repository: sl(), picker: sl()),
  );
  sl.registerFactory(
    () => ExecutionRoomStateNotifier(
      repository: sl(),
      projectRepository: sl(),
      wallRepository: sl(),
      picker: sl(),
    ),
  );
  sl.registerFactory(
    () => ExecutionWallStateNotifier(repository: sl(), picker: sl()),
  );
  sl.registerFactory(
    () => PostRecceProjectStateNotifier(repository: sl(), picker: sl()),
  );
  sl.registerFactory(
    () => PostRecceRoomStateNotifier(
      repository: sl(),
      picker: sl(),
      projectRepository: sl(),
    ),
  );
  sl.registerFactory(
    () => PostRecceWallStateNotifier(repository: sl(), picker: sl()),
  );
  sl.registerFactory(
    () => OtherProjectStateNotifier(
      repository: sl(),
      // picker: sl()
    ),
  );
  sl.registerFactory(
    () => OtherRoomStateNotifier(
      repository: sl(),
      picker: sl(),
      projectRepository: sl(),
    ),
  );
  sl.registerFactory(
    () => OtherWallStateNotifier(repository: sl(), picker: sl()),
  );

  // Repository
  sl.registerLazySingleton<SignUpRepository>(
    () => SignUpRepositoryImpl(dataSource: sl()),
  );

  sl.registerLazySingleton<HomeRepository>(
    () => HomeRepositoryImpl(dataSource: sl(), localDataSource: sl()),
  );

  sl.registerLazySingleton<ForgotPasswordRepository>(
    () => ForgotPasswordRepositoryImpl(dataSource: sl()),
  );

  sl.registerLazySingleton<SetPasswordRepository>(
    () => SetPasswordRepositoryImpl(dataSource: sl()),
  );

  sl.registerLazySingleton<VerfiyOtpRepository>(
    () => VerfiyOtpRepositoryImpl(dataSource: sl()),
  );

  sl.registerLazySingleton<LoginRepository>(
    () => LoginRepositoryImpl(dataSource: sl(), localDataSource: sl()),
  );

  sl.registerLazySingleton<RaiseIssueRepository>(
    () => RaiseIssueRepositoryImpl(dataSource: sl(), localDataSource: sl()),
  );

  sl.registerLazySingleton<StockModuleRepository>(
    () => StockModuleRepositoryImpl(dataSource: sl()),
  );

  sl.registerLazySingleton<ProjectRepository>(
    () => ProjectRepositoryImpl(dataSource: sl(), localDataSource: sl()),
  );

  sl.registerLazySingleton<RoomRepository>(
    () => RoomRepositoryImpl(dataSource: sl(), localDataSource: sl()),
  );

  sl.registerLazySingleton<WallRepository>(
    () => WallRepositoryImpl(localDataSource: sl()),
  );

  sl.registerLazySingleton<ExecutionProjectRepository>(
    () =>
        ExecutionProjectRepositoryImpl(localDataSource: sl(), dataSource: sl()),
  );

  sl.registerLazySingleton<ExecutionRoomRepository>(
    () => ExecutionRoomRepositoryImpl(localDataSource: sl(), dataSource: sl()),
  );

  sl.registerLazySingleton<ExecutionWallRepository>(
    () => ExecutionWallRepositoryImpl(localDataSource: sl(), dataSource: sl()),
  );

  sl.registerLazySingleton<PostRecceProjectRepository>(
    () =>
        PostRecceProjectRepositoryImpl(dataSource: sl(), localDataSource: sl()),
  );

  sl.registerLazySingleton<PostRecceRoomRepository>(
    () => PostRecceRoomRepositoryImpl(dataSource: sl(), localDataSource: sl()),
  );

  sl.registerLazySingleton<PostRecceWallRepository>(
    () => PostRecceWallRepositoryImpl(localDataSource: sl()),
  );

  sl.registerLazySingleton<OtherProjectRepository>(
    () => OtherProjectRepositoryImpl(dataSource: sl(), localDataSource: sl()),
  );

  sl.registerLazySingleton<OtherRoomRepository>(
    () => OtherRoomRepositoryImpl(dataSource: sl(), localDataSource: sl()),
  );

  sl.registerLazySingleton<OtherWallRepository>(
    () => OtherWallRepositoryImpl(localDataSource: sl()),
  );

  // Data Source
  sl.registerLazySingleton<SignUpDataSource>(
    () => SignUpDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<LoginDataSource>(
    () => LoginDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<LoginLocalDataSource>(
    () => LoginLocalDataSourceImpl(userDBPref: sl(instanceName: userBox)),
  );
  sl.registerLazySingleton<HomeDataSource>(
    () => HomeDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<HomeLocalDataSource>(
    () => HomeLocalDataSourceImpl(
      masterDBPref: sl(instanceName: masterBox),
      userDBPref: sl(instanceName: userBox),
    ),
  );
  sl.registerLazySingleton<ForgotPasswordDataSource>(
    () => ForgotPasswordDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<SetPasswordDataSource>(
    () => SetPasswordDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<VerfiyOtpDataSource>(
    () => VerfiyOtpDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<ProjectDataSource>(
    () => ProjectDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<ProjectLocalDataSource>(
    () => ProjectLocalDataSourceImpl(
      planDBPref: sl(instanceName: preReccePlanBox),
      projectDBPref: sl(instanceName: preRecceProjectBox),
    ),
  );
  sl.registerLazySingleton<ExecutionRoomDataSource>(
    () => ExecutionRoomDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<ExecutionWallDataSource>(
    () => ExecutionWallDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<PostRecceRoomDataSource>(
    () => PostRecceRoomDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<OtherRoomDataSource>(
    () => OtherRoomDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<ExecutionProjectLocalDataSource>(
    () => ExecutionProjectLocalDataSourceImpl(
      planDBPref: sl(instanceName: executionPlanBox),
      projectDBPref: sl(instanceName: executionProjectBox),
      panelDBPref: sl(instanceName: executionPanelBox),
      roomDBPref: sl(instanceName: executionRoomBox),
      wallDBPref: sl(instanceName: executionWallBox),
    ),
  );
  sl.registerLazySingleton<PostRecceProjectLocalDataSource>(
    () => PostRecceProjectLocalDataSourceImpl(
      planDBPref: sl(instanceName: postReccePlanBox),
      projectDBPref: sl(instanceName: postRecceProjectBox),
      panelDBPref: sl(instanceName: postReccePanelBox),
      roomDBPref: sl(instanceName: postRecceRoomBox),
      wallDBPref: sl(instanceName: postRecceWallBox),
    ),
  );
  sl.registerLazySingleton<OtherProjectLocalDataSource>(
    () => OtherProjectLocalDataSourceImpl(
      planDBPref: sl(instanceName: otherPlanBox),
      projectDBPref: sl(instanceName: otherProjectBox),
      // panelDBPref: sl(instanceName: otherPanelBox),
      roomDBPref: sl(instanceName: otherRoomBox),
      wallDBPref: sl(instanceName: otherWallBox),
    ),
  );
  sl.registerLazySingleton<ExecutionWallLocalDataSource>(
    () => ExecutionWallLocalDataSourceImpl(
      panelDBPref: sl(instanceName: executionPanelBox),
      wallDBPref: sl(instanceName: executionWallBox),
    ),
  );
  sl.registerLazySingleton<PostRecceWallLocalDataSource>(
    () => PostRecceWallLocalDataSourceImpl(
      panelDBPref: sl(instanceName: postReccePanelBox),
      wallDBPref: sl(instanceName: postRecceWallBox),
    ),
  );
  sl.registerLazySingleton<OtherWallLocalDataSource>(
    () => OtherWallLocalDataSourceImpl(
      // panelDBPref: sl(instanceName: otherPanelBox),
      wallDBPref: sl(instanceName: otherWallBox),
    ),
  );
  sl.registerLazySingleton<ExecutionProjectDataSource>(
    () => ExecutionProjectDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<PostRecceProjectDataSource>(
    () => PostRecceProjectDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<OtherProjectDataSource>(
    () => OtherProjectDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<ExecutionRoomLocalDataSource>(
    () => ExecutionRoomLocalDataSourceImpl(
      roomDBPref: sl(instanceName: executionRoomBox),
      wallDBPref: sl(instanceName: executionWallBox),
    ),
  );
  sl.registerLazySingleton<PostRecceRoomLocalDataSource>(
    () => PostRecceRoomLocalDataSourceImpl(
      roomDBPref: sl(instanceName: postRecceRoomBox),
      wallDBPref: sl(instanceName: postRecceWallBox),
    ),
  );
  sl.registerLazySingleton<OtherRoomLocalDataSource>(
    () => OtherRoomLocalDataSourceImpl(
      roomDBPref: sl(instanceName: otherRoomBox),
      wallDBPref: sl(instanceName: otherWallBox),
    ),
  );
  sl.registerLazySingleton<RoomDataSource>(
    () => RoomDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<RoomLocalDataSource>(
    () => RoomLocalDataSourceImpl(
      roomDBPref: sl(instanceName: preRecceRoomBox),
      wallDBPref: sl(instanceName: preRecceWallBox),
    ),
  );
  sl.registerLazySingleton<WallLocalDataSource>(
    () => WallLocalDataSourceImpl(
      wallDBPref: sl(instanceName: preRecceWallBox),
      objectDBPref: sl(instanceName: preRecceObjectBox),
    ),
  );
  sl.registerLazySingleton<RaiseIssueDataSource>(
    () => RaiseIssueDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<StockModuleDataSource>(
    () => StockModuleDataSourceImpl(dioClient: sl()),
  );
  sl.registerLazySingleton<RaiseIssueLocalDataSource>(
    () => RaiseIssueLocalDataSourceImpl(
      executionpanelDBPref: sl(instanceName: executionPanelBox),
      preRecceprojectDBPref: sl(instanceName: preRecceProjectBox),
      preRecceplanDBPref: sl(instanceName: preReccePlanBox),
      preRecceroomDBPref: sl(instanceName: preRecceRoomBox),
      preReccewallDBPref: sl(instanceName: preRecceWallBox),
      executionprojectDBPref: sl(instanceName: executionProjectBox),
      executionplanDBPref: sl(instanceName: executionPlanBox),
      executionroomDBPref: sl(instanceName: executionRoomBox),
      executionwallDBPref: sl(instanceName: executionWallBox),
      postRecceprojectDBPref: sl(instanceName: postRecceProjectBox),
      postRecceplanDBPref: sl(instanceName: postReccePlanBox),
      postRecceroomDBPref: sl(instanceName: postRecceRoomBox),
      postReccewallDBPref: sl(instanceName: postRecceWallBox),
      postReccepanelDBPref: sl(instanceName: postReccePanelBox),
      otherprojectDBPref: sl(instanceName: otherProjectBox),
      otherplanDBPref: sl(instanceName: otherPlanBox),
      otherroomDBPref: sl(instanceName: otherRoomBox),
      otherwallDBPref: sl(instanceName: otherWallBox),
    ),
  );

  // Config
  //! User DB
  final masterDB = AppLocalPrefs(masterBox);
  await masterDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => masterDB,
    instanceName: masterBox,
  );
  //! User DB
  final userDB = AppLocalPrefs(userBox);
  await userDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(() => userDB, instanceName: userBox);
  //! Pre Recce Prjoect DB
  final preRecceProjectDB = AppLocalPrefs(preRecceProjectBox);
  await preRecceProjectDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => preRecceProjectDB,
    instanceName: preRecceProjectBox,
  );
  //! Pre Recce Plan DB
  final preReccePlanDB = AppLocalPrefs(preReccePlanBox);
  await preReccePlanDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => preReccePlanDB,
    instanceName: preReccePlanBox,
  );
  //! Pre Recce Room DB
  final preRecceRoomDB = AppLocalPrefs(preRecceRoomBox);
  await preRecceRoomDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => preRecceRoomDB,
    instanceName: preRecceRoomBox,
  );
  //! Pre Recce Wall DB
  final preRecceWallDB = AppLocalPrefs(preRecceWallBox);
  await preRecceWallDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => preRecceWallDB,
    instanceName: preRecceWallBox,
  );
  //! Pre Recce Object DB
  final preRecceOjectDB = AppLocalPrefs(preRecceObjectBox);
  await preRecceOjectDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => preRecceOjectDB,
    instanceName: preRecceObjectBox,
  );
  //! Execution Prjoect DB
  final executionProjectDB = AppLocalPrefs(executionProjectBox);
  await executionProjectDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => executionProjectDB,
    instanceName: executionProjectBox,
  );
  //! Execution Plan DB
  final executionPlanDB = AppLocalPrefs(executionPlanBox);
  await executionPlanDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => executionPlanDB,
    instanceName: executionPlanBox,
  );
  //! Execution Room DB
  final executionRoomDB = AppLocalPrefs(executionRoomBox);
  await executionRoomDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => executionRoomDB,
    instanceName: executionRoomBox,
  );
  //! Execution Wall DB
  final executionWallDB = AppLocalPrefs(executionWallBox);
  await executionWallDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => executionWallDB,
    instanceName: executionWallBox,
  );
  //! Execution Panel DB
  final executionPanelDB = AppLocalPrefs(executionPanelBox);
  await executionPanelDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => executionPanelDB,
    instanceName: executionPanelBox,
  );
  //! Post Recce Prjoect DB
  final postRecceProjectDB = AppLocalPrefs(postRecceProjectBox);
  await postRecceProjectDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => postRecceProjectDB,
    instanceName: postRecceProjectBox,
  );
  //! Post Recce Plan DB
  final postReccePlanDB = AppLocalPrefs(postReccePlanBox);
  await postReccePlanDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => postReccePlanDB,
    instanceName: postReccePlanBox,
  );
  //! Post Recce Room DB
  final postRecceRoomDB = AppLocalPrefs(postRecceRoomBox);
  await postRecceRoomDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => postRecceRoomDB,
    instanceName: postRecceRoomBox,
  );
  //! Post Recce Wall DB
  final postRecceWallDB = AppLocalPrefs(postRecceWallBox);
  await postRecceWallDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => postRecceWallDB,
    instanceName: postRecceWallBox,
  );
  //! Post Recce Panel DB
  final postReccePanelDB = AppLocalPrefs(postReccePanelBox);
  await postReccePanelDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => postReccePanelDB,
    instanceName: postReccePanelBox,
  );
  //! Other Prjoect DB
  final otherProjectDB = AppLocalPrefs(otherProjectBox);
  await otherProjectDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => otherProjectDB,
    instanceName: otherProjectBox,
  );
  //! Other Plan DB
  final otherPlanDB = AppLocalPrefs(otherPlanBox);
  await otherPlanDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => otherPlanDB,
    instanceName: otherPlanBox,
  );
  //! Other Room DB
  final otherRoomDB = AppLocalPrefs(otherRoomBox);
  await otherRoomDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => otherRoomDB,
    instanceName: otherRoomBox,
  );
  //! Other Wall DB
  final otherWallDB = AppLocalPrefs(otherWallBox);
  await otherWallDB.init();
  sl.registerLazySingleton<AppLocalPrefs>(
    () => otherWallDB,
    instanceName: otherWallBox,
  );
  // //! Other Panel DB
  // final otherPanelDB = AppLocalPrefs(otherPanelBox);
  // await otherPanelDB.init();
  // sl.registerLazySingleton<AppLocalPrefs>(
  //   () => otherPanelDB,
  //   instanceName: otherPanelBox,
  // );

  // Internal
  sl.registerLazySingleton(() => DioClient());
  sl.registerLazySingleton<ImageVideoPicker>(() => ImageVideoPicker());
}
