// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Mis rutinas';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonDelete => 'Eliminar';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonSave => 'Guardar';

  @override
  String get commonShortVersion => 'Versión corta';

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pasos',
      one: '1 paso',
      zero: 'Ningún paso',
    );
    return '$_temp0';
  }

  @override
  String routineTimersTotal(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'temporizadores: $duration',
      one: 'temporizador: $duration',
    );
    return '$_temp0';
  }

  @override
  String get dayToday => 'Hoy';

  @override
  String get dayYesterday => 'Ayer';

  @override
  String get homeNewRoutine => 'Nueva rutina';

  @override
  String get homeEmptyTitle => 'Todavía no hay rutinas';

  @override
  String get homeEmptyBody =>
      'Una rutina es una serie de pasos que se muestran de uno en uno. Crea la tuya o vuelve a empezar con los ejemplos.';

  @override
  String get homeEmptyCreate => 'Crear una rutina';

  @override
  String get homeEmptyRestoreExamples => 'Recuperar las rutinas de ejemplo';

  @override
  String homePausedTitle(String name) {
    return 'En pausa: $name';
  }

  @override
  String get homePausedSubtitle => 'Sigue justo donde lo dejaste';

  @override
  String get homeResume => 'Continuar';

  @override
  String get homeRestart => 'Volver a empezar';

  @override
  String get homeResumeOrRestartTitle => 'Esta rutina está en pausa';

  @override
  String homeResumeOrRestartBody(String name) {
    return '¿Continuar «$name» donde la dejaste o volver a empezarla desde el principio?';
  }

  @override
  String get homeDuplicate => 'Duplicar';

  @override
  String homeDuplicateName(String name) {
    return '$name (copia)';
  }

  @override
  String get homeMoveUp => 'Subir';

  @override
  String get homeMoveDown => 'Bajar';

  @override
  String get homeDeleteTitle => '¿Eliminar esta rutina?';

  @override
  String homeDeleteBody(String name) {
    return '«$name» se eliminará de forma definitiva. Se conserva el historial de sus sesiones.';
  }

  @override
  String homeRoutineMenu(String name) {
    return 'Opciones de «$name»';
  }

  @override
  String get homeNowTitle => 'Ahora';

  @override
  String get homeNowStart => 'Empezar';

  @override
  String get homeOthersTitle => 'Otras rutinas';

  @override
  String homeStartShortVersion(String name) {
    return 'Versión corta de «$name»';
  }

  @override
  String get editorTitleNew => 'Nueva rutina';

  @override
  String get editorTitleEdit => 'Editar la rutina';

  @override
  String get editorUseTemplate => 'Partir de un modelo';

  @override
  String get editorRoutineIcon => 'Icono de la rutina';

  @override
  String get editorNameLabel => 'Nombre de la rutina';

  @override
  String get editorNameRequired => 'Ponle un nombre a la rutina';

  @override
  String get editorStepsTitle => 'Pasos';

  @override
  String get editorStepHint => 'Nombre del paso';

  @override
  String get editorAddStep => 'Añadir un paso';

  @override
  String get editorDeleteStep => 'Quitar este paso';

  @override
  String get editorDragStep => 'Mantén pulsado para mover';

  @override
  String get editorStepIcon => 'Icono del paso';

  @override
  String get editorIconChip => 'Icono';

  @override
  String get editorEssentialChip => 'Esencial';

  @override
  String get editorEssentialHint =>
      'Los pasos esenciales forman la versión corta, para los días difíciles.';

  @override
  String get editorPhotoChip => 'Foto';

  @override
  String get editorPhotoTitle => 'Foto del paso';

  @override
  String get editorPhotoHint =>
      'Sustituye al icono y se queda en este dispositivo.';

  @override
  String get editorPhotoGallery => 'Elegir una foto';

  @override
  String get editorPhotoCamera => 'Hacer una foto';

  @override
  String get editorPhotoRemove => 'Quitar la foto';

  @override
  String get editorPhotoUnavailable => 'No se ha podido usar esta foto.';

  @override
  String get editorValidationMessage =>
      'Ponle un nombre a la rutina y al menos un paso.';

  @override
  String get editorDiscardTitle => '¿Salir sin guardar?';

  @override
  String get editorDiscardBody => 'Tus cambios no se conservarán.';

  @override
  String get editorDiscardConfirm => 'Salir';

  @override
  String get editorDiscardKeepEditing => 'Seguir editando';

  @override
  String get editorTemplateReplaceTitle => '¿Sustituir por el modelo?';

  @override
  String get editorTemplateReplaceBody =>
      'El nombre y los pasos que ya has escrito se sustituirán por los del modelo.';

  @override
  String get editorTemplateReplaceConfirm => 'Sustituir';

  @override
  String get editorReminderTitle => 'Recordatorios';

  @override
  String get editorReminderSwitch => 'Recordármelo';

  @override
  String get editorReminderHint =>
      'Una notificación discreta, a la hora elegida.';

  @override
  String get editorReminderTime => 'Hora';

  @override
  String get editorReminderAdd => 'Añadir un recordatorio';

  @override
  String get editorReminderRemove => 'Quitar este recordatorio';

  @override
  String get editorReminderNoDays =>
      'Ningún día elegido: el recordatorio no se programará.';

  @override
  String get editorReminderDenied =>
      'Las notificaciones están desactivadas para esta aplicación. El recordatorio se ha guardado, pero solo se mostrará cuando permitas las notificaciones en los ajustes.';

  @override
  String get templatesTitle => 'Modelos';

  @override
  String get templatesHint =>
      'Un punto de partida que puedes adaptar libremente.';

  @override
  String get durationPickerTitle => 'Duración del paso';

  @override
  String get durationPickerConfirm => 'Aceptar';

  @override
  String get durationNoLimit => 'Sin límite';

  @override
  String get iconPickerTitle => 'Elegir un icono';

  @override
  String iconPickerItem(int number) {
    return 'Icono $number';
  }

  @override
  String get reminderEveryDay => 'todos los días';

  @override
  String get reminderWeekdays => 'de lunes a viernes';

  @override
  String get reminderWeekends => 'los fines de semana';

  @override
  String get reminderNotificationBody => 'Es el momento, cuando quieras.';

  @override
  String get reminderChannelName => 'Recordatorios de rutinas';

  @override
  String get reminderChannelDescription =>
      'Notificación a la hora elegida para una rutina.';

  @override
  String get reminderActionStart => 'Empezar';

  @override
  String get reminderActionSnooze => 'En 10 min';

  @override
  String timerAlertBody(String step) {
    return 'Paso actual: $step';
  }

  @override
  String get timerAlertChannelName => 'Fin del temporizador';

  @override
  String get timerAlertChannelDescription =>
      'Avisa cuando un temporizador termina y la aplicación no está en pantalla.';

  @override
  String playerStepOf(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get playerNext => 'Paso siguiente';

  @override
  String get playerFinish => 'Terminar';

  @override
  String get playerPrevious => 'Paso anterior';

  @override
  String get playerPause => 'Pausa';

  @override
  String get playerFinishLater => 'Terminar en otro momento';

  @override
  String get playerTimerDone => 'Temporizador terminado';

  @override
  String get playerAddMinute => '+ 1 min';

  @override
  String get playerSwitchToShort => 'Pasar a la versión corta';

  @override
  String get timerAlertOfferTitle => '¿Avisarte la próxima vez?';

  @override
  String get timerAlertOfferBody =>
      'El temporizador ha terminado mientras la aplicación no estaba en pantalla. Una notificación puede avisarte, incluso con la pantalla apagada. Es posible que Android te pida permiso.';

  @override
  String get timerAlertOfferDecline => 'No, gracias';

  @override
  String get timerAlertOfferAccept => 'Activar';

  @override
  String get timerAlertDenied =>
      'Android no lo ha permitido: no cambia nada. Puedes volver a intentarlo en los ajustes.';

  @override
  String get playerNoSteps => 'Esta rutina todavía no tiene pasos.';

  @override
  String get playerDoneTitle => 'Rutina terminada';

  @override
  String playerDoneBody(String name) {
    return '«$name» ha terminado.';
  }

  @override
  String playerDoneDuration(String duration) {
    return 'En $duration';
  }

  @override
  String get playerDoneButton => 'Volver a mis rutinas';

  @override
  String get playerBadgeUnlocked => 'Nueva insignia';

  @override
  String get historyTitle => 'Historial';

  @override
  String get historyEmpty => 'Todavía no hay ninguna sesión registrada.';

  @override
  String get historyCompleted => 'Completada';

  @override
  String get historyInterrupted => 'Interrumpida';

  @override
  String historyStatTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rutinas completadas',
      one: 'rutina completada',
    );
    return '$_temp0';
  }

  @override
  String get historyStatWeek => 'en los últimos 7 días';

  @override
  String get historyStatTime => 'en rutinas';

  @override
  String get badgesTitle => 'Insignias';

  @override
  String badgesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas completadas.',
      one: '1 rutina completada.',
      zero: 'Todavía no hay rutinas completadas.',
    );
    return '$_temp0';
  }

  @override
  String badgeLockedHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Después de $count rutinas completadas.',
      one: 'Después de 1 rutina completada.',
    );
    return '$_temp0';
  }

  @override
  String badgeDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas completadas.',
      one: 'Una rutina completada.',
    );
    return '$_temp0';
  }

  @override
  String badgeTitleGeneric(int count) {
    return '$count rutinas';
  }

  @override
  String get badgeTitle1 => 'Primera vez';

  @override
  String get badgeTitle3 => 'Un hábito que toma forma';

  @override
  String get badgeTitle7 => 'Una semana de rutinas';

  @override
  String get badgeTitle15 => 'Ya sale solo';

  @override
  String get badgeTitle30 => 'Un mes de rutinas';

  @override
  String get badgeTitle60 => 'Bien asentado';

  @override
  String get badgeTitle100 => 'Cien rutinas';

  @override
  String get badgeTitle150 => 'Ciento cincuenta rutinas';

  @override
  String get badgeTitle200 => 'Doscientas rutinas';

  @override
  String get badgeTitle300 => 'Trescientas rutinas';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSectionAppearance => 'Apariencia';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Sistema';

  @override
  String get settingsSectionHome => 'Inicio';

  @override
  String get settingsShowSuggestion => 'Proponer una rutina';

  @override
  String get settingsShowSuggestionHint =>
      'Una tarjeta «Ahora» en la parte superior del inicio, según la hora y tus costumbres.';

  @override
  String get settingsSectionPlayer => 'Durante una rutina';

  @override
  String get settingsKeepScreenOn => 'Mantener la pantalla encendida';

  @override
  String get settingsKeepScreenOnHint =>
      'La pantalla no se apaga mientras se muestra una rutina.';

  @override
  String get settingsShowRemainingTime => 'Mostrar el tiempo restante';

  @override
  String get settingsShowRemainingTimeHint =>
      'Si se desactiva, solo el anillo indica el tiempo, sin números.';

  @override
  String get settingsSound => 'Sonido';

  @override
  String get settingsSoundHint =>
      'Una campanilla suave al terminar un temporizador.';

  @override
  String get settingsHaptics => 'Vibración';

  @override
  String get settingsTimerAlert => 'Fin del temporizador, pantalla apagada';

  @override
  String get settingsTimerAlertHint =>
      'Una notificación si un temporizador termina cuando la aplicación no está en pantalla.';

  @override
  String get settingsTimerAlertMissing =>
      'Android no lo permite por ahora. Desactiva y vuelve a activar este ajuste para intentarlo de nuevo.';

  @override
  String get settingsSpeakSteps => 'Leer los pasos en voz alta';

  @override
  String get settingsSpeakStepsHint =>
      'Con la voz del dispositivo, sin conexión.';

  @override
  String get settingsSpeakStepsUnavailable =>
      'No hay ninguna voz sin conexión instalada para este idioma. Puedes añadir una en los ajustes de Android, en «Síntesis de voz».';

  @override
  String get settingsCelebrations => 'Confeti';

  @override
  String get settingsCelebrationsHint => 'Solo al conseguir una insignia.';

  @override
  String get settingsSectionReminders => 'Recordatorios';

  @override
  String get settingsNotifications => 'Notificaciones';

  @override
  String get settingsNotificationsChecking => 'Comprobando…';

  @override
  String get settingsNotificationsAllowed => 'Permitidas';

  @override
  String get settingsNotificationsBlocked =>
      'No permitidas: los recordatorios no se pueden mostrar.';

  @override
  String get settingsNotificationsAllow => 'Permitir';

  @override
  String get settingsNotificationsDenied =>
      'Las notificaciones siguen desactivadas. Puedes permitirlas en los ajustes de Android de la aplicación.';

  @override
  String get settingsRemindersHint =>
      'Cada recordatorio se configura en su rutina. Llega a su hora si las alarmas están permitidas; si no, Android puede moverlo, a veces casi una hora.';

  @override
  String get settingsSectionBackup => 'Copia de seguridad';

  @override
  String get settingsBackupSave => 'Guardar una copia de seguridad';

  @override
  String get settingsBackupSaveHint =>
      'Un archivo con tus rutinas, fotos, historial e insignias. Tú eliges dónde guardarlo.';

  @override
  String get settingsBackupRestore => 'Restaurar una copia de seguridad';

  @override
  String get settingsBackupRestoreHint =>
      'Sustituye el contenido de la aplicación por el del archivo.';

  @override
  String get backupSaved => 'Copia de seguridad guardada.';

  @override
  String get backupSaveFailed =>
      'No se ha podido guardar la copia de seguridad.';

  @override
  String get backupConfirmTitle => '¿Sustituir por esta copia de seguridad?';

  @override
  String backupConfirmBody(String date, String routines, String runs) {
    return 'Copia de seguridad del $date: $routines, $runs. Se sustituirá todo lo que hay ahora en la aplicación.';
  }

  @override
  String backupRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rutinas',
      one: '1 rutina',
      zero: 'ninguna rutina',
    );
    return '$_temp0';
  }

  @override
  String backupRunCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sesiones',
      one: '1 sesión',
      zero: 'ninguna sesión',
    );
    return '$_temp0';
  }

  @override
  String get backupConfirmReplace => 'Sustituir';

  @override
  String get backupRestored => 'Copia de seguridad restaurada.';

  @override
  String get backupErrorNotABackup =>
      'Este archivo no es una copia de seguridad de esta aplicación. No ha cambiado nada.';

  @override
  String get backupErrorNewer =>
      'Esta copia de seguridad viene de una versión más reciente de la aplicación. Actualiza la aplicación y vuelve a intentarlo. No ha cambiado nada.';

  @override
  String get backupErrorCorrupted =>
      'Este archivo está dañado y no se puede restaurar. No ha cambiado nada.';

  @override
  String get backupErrorTooLarge =>
      'Este archivo es demasiado grande para ser una copia de seguridad de esta aplicación. No ha cambiado nada.';

  @override
  String get backupRestoreFailed =>
      'No se ha podido restaurar la copia de seguridad. No ha cambiado nada.';

  @override
  String get settingsSectionAbout => 'Acerca de';

  @override
  String get settingsPrivacy => 'Privacidad';

  @override
  String get settingsPrivacyHint =>
      'Sin cuenta y sin publicidad. Tus rutinas se quedan en este dispositivo.';

  @override
  String get settingsVersion => 'Versión';

  @override
  String get settingsLicenses => 'Licencias de código abierto';
}
