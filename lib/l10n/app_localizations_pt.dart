// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Minhas rotinas';

  @override
  String get commonCancel => 'Cancelar';

  @override
  String get commonDelete => 'Excluir';

  @override
  String get commonEdit => 'Editar';

  @override
  String get commonSave => 'Salvar';

  @override
  String get commonShortVersion => 'Versão curta';

  @override
  String stepCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count etapas',
      one: '1 etapa',
      zero: 'Nenhuma etapa',
    );
    return '$_temp0';
  }

  @override
  String routineTimersTotal(int count, String duration) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'timers: $duration',
      one: 'timer: $duration',
    );
    return '$_temp0';
  }

  @override
  String get dayToday => 'Hoje';

  @override
  String get dayYesterday => 'Ontem';

  @override
  String get homeNewRoutine => 'Nova rotina';

  @override
  String get homeEmptyTitle => 'Nenhuma rotina por enquanto';

  @override
  String get homeEmptyBody =>
      'Uma rotina é uma sequência de etapas mostradas uma de cada vez. Crie a sua ou recomece a partir dos exemplos.';

  @override
  String get homeEmptyCreate => 'Criar uma rotina';

  @override
  String get homeEmptyRestoreExamples =>
      'Trazer de volta as rotinas de exemplo';

  @override
  String homePausedTitle(String name) {
    return 'Em pausa: $name';
  }

  @override
  String get homePausedSubtitle => 'Continue exatamente de onde parou';

  @override
  String get homeResume => 'Continuar';

  @override
  String get homeRestart => 'Recomeçar';

  @override
  String get homeResumeOrRestartTitle => 'Esta rotina está em pausa';

  @override
  String homeResumeOrRestartBody(String name) {
    return 'Continuar “$name” de onde você parou ou recomeçar do início?';
  }

  @override
  String get homeDuplicate => 'Duplicar';

  @override
  String homeDuplicateName(String name) {
    return '$name (cópia)';
  }

  @override
  String get homeMoveUp => 'Mover para cima';

  @override
  String get homeMoveDown => 'Mover para baixo';

  @override
  String get homeDeleteTitle => 'Excluir esta rotina?';

  @override
  String homeDeleteBody(String name) {
    return '“$name” será excluída definitivamente. O histórico das sessões dela é mantido.';
  }

  @override
  String homeRoutineMenu(String name) {
    return 'Opções de “$name”';
  }

  @override
  String get homeNowTitle => 'Agora';

  @override
  String get homeNowStart => 'Começar';

  @override
  String get homeOthersTitle => 'Outras rotinas';

  @override
  String homeStartShortVersion(String name) {
    return 'Versão curta de “$name”';
  }

  @override
  String get editorTitleNew => 'Nova rotina';

  @override
  String get editorTitleEdit => 'Editar a rotina';

  @override
  String get editorUseTemplate => 'Partir de um modelo';

  @override
  String get editorRoutineIcon => 'Ícone da rotina';

  @override
  String get editorNameLabel => 'Nome da rotina';

  @override
  String get editorNameRequired => 'Dê um nome à rotina';

  @override
  String get editorStepsTitle => 'Etapas';

  @override
  String get editorStepHint => 'Nome da etapa';

  @override
  String get editorAddStep => 'Adicionar uma etapa';

  @override
  String get editorDeleteStep => 'Remover esta etapa';

  @override
  String get editorDragStep => 'Segure para mover';

  @override
  String get editorStepIcon => 'Ícone da etapa';

  @override
  String get editorIconChip => 'Ícone';

  @override
  String get editorEssentialChip => 'Essencial';

  @override
  String get editorEssentialHint =>
      'As etapas essenciais formam a versão curta, para os dias difíceis.';

  @override
  String get editorPhotoChip => 'Foto';

  @override
  String get editorPhotoTitle => 'Foto da etapa';

  @override
  String get editorPhotoHint =>
      'Ela substitui o ícone e fica neste dispositivo.';

  @override
  String get editorPhotoGallery => 'Escolher uma foto';

  @override
  String get editorPhotoCamera => 'Tirar uma foto';

  @override
  String get editorPhotoRemove => 'Remover a foto';

  @override
  String get editorPhotoUnavailable => 'Não foi possível usar esta foto.';

  @override
  String get editorValidationMessage =>
      'Dê à rotina um nome e pelo menos uma etapa.';

  @override
  String get editorDiscardTitle => 'Sair sem salvar?';

  @override
  String get editorDiscardBody => 'Suas alterações não serão mantidas.';

  @override
  String get editorDiscardConfirm => 'Sair';

  @override
  String get editorDiscardKeepEditing => 'Continuar editando';

  @override
  String get editorTemplateReplaceTitle => 'Substituir pelo modelo?';

  @override
  String get editorTemplateReplaceBody =>
      'O nome e as etapas que você já digitou serão substituídos pelos do modelo.';

  @override
  String get editorTemplateReplaceConfirm => 'Substituir';

  @override
  String get editorReminderTitle => 'Lembretes';

  @override
  String get editorReminderSwitch => 'Quero um lembrete';

  @override
  String get editorReminderHint =>
      'Uma notificação discreta, no horário escolhido.';

  @override
  String get editorReminderTime => 'Horário';

  @override
  String get editorReminderAdd => 'Adicionar um lembrete';

  @override
  String get editorReminderRemove => 'Remover este lembrete';

  @override
  String get editorReminderNoDays =>
      'Nenhum dia escolhido: o lembrete não será programado.';

  @override
  String get editorReminderDenied =>
      'As notificações estão desativadas para este app. O lembrete foi salvo, mas só vai aparecer quando as notificações forem permitidas nas configurações.';

  @override
  String get templatesTitle => 'Modelos';

  @override
  String get templatesHint => 'Um ponto de partida para adaptar como quiser.';

  @override
  String get durationPickerTitle => 'Duração da etapa';

  @override
  String get durationPickerConfirm => 'Confirmar';

  @override
  String get durationNoLimit => 'Sem limite';

  @override
  String get iconPickerTitle => 'Escolher um ícone';

  @override
  String iconPickerItem(int number) {
    return 'Ícone $number';
  }

  @override
  String get reminderEveryDay => 'todos os dias';

  @override
  String get reminderWeekdays => 'de segunda a sexta';

  @override
  String get reminderWeekends => 'nos fins de semana';

  @override
  String get reminderNotificationBody => 'Chegou a hora, quando você quiser.';

  @override
  String get reminderChannelName => 'Lembretes de rotinas';

  @override
  String get reminderChannelDescription =>
      'Notificação no horário escolhido para uma rotina.';

  @override
  String get reminderActionStart => 'Começar';

  @override
  String get reminderActionSnooze => 'Em 10 min';

  @override
  String timerAlertBody(String step) {
    return 'Etapa atual: $step';
  }

  @override
  String get timerAlertChannelName => 'Fim do timer';

  @override
  String get timerAlertChannelDescription =>
      'Avisa quando um timer termina e o app não está na tela.';

  @override
  String playerStepOf(int current, int total) {
    return 'Etapa $current de $total';
  }

  @override
  String get playerNext => 'Próxima etapa';

  @override
  String get playerFinish => 'Concluir';

  @override
  String get playerPrevious => 'Etapa anterior';

  @override
  String get playerPause => 'Pausar';

  @override
  String get playerFinishLater => 'Terminar em outro momento';

  @override
  String get playerTimerDone => 'Timer encerrado';

  @override
  String get playerAddMinute => '+ 1 min';

  @override
  String get playerSwitchToShort => 'Mudar para a versão curta';

  @override
  String get timerAlertOfferTitle => 'Avisar você na próxima vez?';

  @override
  String get timerAlertOfferBody =>
      'O timer terminou enquanto o app não estava na tela. Uma notificação pode avisar você, mesmo com a tela apagada. Talvez o Android peça sua permissão.';

  @override
  String get timerAlertOfferDecline => 'Agora não';

  @override
  String get timerAlertOfferAccept => 'Ativar';

  @override
  String get timerAlertDenied =>
      'O Android não permitiu: nada muda. Você pode tentar de novo nas configurações.';

  @override
  String get playerNoSteps => 'Esta rotina ainda não tem etapas.';

  @override
  String get playerDoneTitle => 'Rotina concluída';

  @override
  String playerDoneBody(String name) {
    return '“$name” foi concluída.';
  }

  @override
  String playerDoneDuration(String duration) {
    return 'Em $duration';
  }

  @override
  String get playerDoneButton => 'Voltar às minhas rotinas';

  @override
  String get playerBadgeUnlocked => 'Nova medalha';

  @override
  String get historyTitle => 'Histórico';

  @override
  String get historyEmpty => 'Nenhuma sessão registrada por enquanto.';

  @override
  String get historyCompleted => 'Concluída';

  @override
  String get historyInterrupted => 'Interrompida';

  @override
  String historyStatTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'rotinas concluídas',
      one: 'rotina concluída',
    );
    return '$_temp0';
  }

  @override
  String get historyStatWeek => 'nos últimos 7 dias';

  @override
  String get historyStatTime => 'em rotinas';

  @override
  String get badgesTitle => 'Medalhas';

  @override
  String badgesSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rotinas concluídas.',
      one: '1 rotina concluída.',
      zero: 'Nenhuma rotina concluída por enquanto.',
    );
    return '$_temp0';
  }

  @override
  String badgeLockedHint(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Depois de $count rotinas concluídas.',
      one: 'Depois de 1 rotina concluída.',
    );
    return '$_temp0';
  }

  @override
  String badgeDescription(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rotinas concluídas.',
      one: 'Uma rotina concluída.',
    );
    return '$_temp0';
  }

  @override
  String badgeTitleGeneric(int count) {
    return '$count rotinas';
  }

  @override
  String get badgeTitle1 => 'Primeira vez';

  @override
  String get badgeTitle3 => 'Um hábito nascendo';

  @override
  String get badgeTitle7 => 'Uma semana de rotinas';

  @override
  String get badgeTitle15 => 'Ficando natural';

  @override
  String get badgeTitle30 => 'Um mês de rotinas';

  @override
  String get badgeTitle60 => 'Bem firme';

  @override
  String get badgeTitle100 => 'Cem rotinas';

  @override
  String get badgeTitle150 => 'Cento e cinquenta rotinas';

  @override
  String get badgeTitle200 => 'Duzentas rotinas';

  @override
  String get badgeTitle300 => 'Trezentas rotinas';

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get settingsSectionAppearance => 'Aparência';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get settingsThemeSystem => 'Sistema';

  @override
  String get settingsThemeLight => 'Claro';

  @override
  String get settingsThemeDark => 'Escuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsLanguageSystem => 'Sistema';

  @override
  String get settingsSectionHome => 'Tela inicial';

  @override
  String get settingsShowSuggestion => 'Sugerir uma rotina';

  @override
  String get settingsShowSuggestionHint =>
      'Um cartão “Agora” no topo da tela inicial, de acordo com a hora e seus hábitos.';

  @override
  String get settingsSectionPlayer => 'Durante uma rotina';

  @override
  String get settingsKeepScreenOn => 'Manter a tela ligada';

  @override
  String get settingsKeepScreenOnHint =>
      'A tela não se apaga enquanto uma rotina está sendo mostrada.';

  @override
  String get settingsShowRemainingTime => 'Mostrar o tempo restante';

  @override
  String get settingsShowRemainingTimeHint =>
      'Se desativado, só o anel indica o tempo, sem números.';

  @override
  String get settingsSound => 'Som';

  @override
  String get settingsSoundHint => 'Um toque suave no fim de um timer.';

  @override
  String get settingsHaptics => 'Vibração';

  @override
  String get settingsTimerAlert => 'Fim do timer, tela apagada';

  @override
  String get settingsTimerAlertHint =>
      'Uma notificação se um timer terminar quando o app não estiver na tela.';

  @override
  String get settingsTimerAlertMissing =>
      'O Android não permite no momento. Desative e ative de novo esta opção para tentar outra vez.';

  @override
  String get settingsSpeakSteps => 'Ler as etapas em voz alta';

  @override
  String get settingsSpeakStepsHint => 'Com a voz do dispositivo, sem conexão.';

  @override
  String get settingsSpeakStepsUnavailable =>
      'Nenhuma voz off-line está instalada para este idioma. Você pode adicionar uma nas configurações do Android, em “Conversão de texto em voz”.';

  @override
  String get settingsCelebrations => 'Confete';

  @override
  String get settingsCelebrationsHint => 'Só quando você ganha uma medalha.';

  @override
  String get settingsSectionReminders => 'Lembretes';

  @override
  String get settingsNotifications => 'Notificações';

  @override
  String get settingsNotificationsChecking => 'Verificando…';

  @override
  String get settingsNotificationsAllowed => 'Permitidas';

  @override
  String get settingsNotificationsBlocked =>
      'Não permitidas: os lembretes não podem aparecer.';

  @override
  String get settingsNotificationsAllow => 'Permitir';

  @override
  String get settingsNotificationsDenied =>
      'As notificações continuam desativadas. Você pode permiti-las nas configurações do Android para este app.';

  @override
  String get settingsRemindersHint =>
      'Cada lembrete é definido na própria rotina. Ele chega na hora certa se os alarmes forem permitidos; caso contrário, o Android pode mudar o horário, às vezes em quase uma hora.';

  @override
  String get settingsSectionBackup => 'Backup';

  @override
  String get settingsBackupSave => 'Salvar um backup';

  @override
  String get settingsBackupSaveHint =>
      'Um arquivo com suas rotinas, fotos, histórico e medalhas. Você escolhe onde guardar.';

  @override
  String get settingsBackupRestore => 'Restaurar um backup';

  @override
  String get settingsBackupRestoreHint =>
      'Substitui o conteúdo do app pelo conteúdo do arquivo.';

  @override
  String get backupSaved => 'Backup salvo.';

  @override
  String get backupSaveFailed => 'Não foi possível salvar o backup.';

  @override
  String get backupConfirmTitle => 'Substituir por este backup?';

  @override
  String backupConfirmBody(String date, String routines, String runs) {
    return 'Backup de $date: $routines, $runs. Tudo o que está no app agora será substituído.';
  }

  @override
  String backupRoutineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rotinas',
      one: '1 rotina',
      zero: 'nenhuma rotina',
    );
    return '$_temp0';
  }

  @override
  String backupRunCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sessões',
      one: '1 sessão',
      zero: 'nenhuma sessão',
    );
    return '$_temp0';
  }

  @override
  String get backupConfirmReplace => 'Substituir';

  @override
  String get backupRestored => 'Backup restaurado.';

  @override
  String get backupErrorNotABackup =>
      'Este arquivo não é um backup deste app. Nada mudou.';

  @override
  String get backupErrorNewer =>
      'Este backup vem de uma versão mais recente do app. Atualize o app e tente de novo. Nada mudou.';

  @override
  String get backupErrorCorrupted =>
      'Este arquivo está danificado e não pode ser restaurado. Nada mudou.';

  @override
  String get backupErrorTooLarge =>
      'Este arquivo é grande demais para ser um backup deste app. Nada mudou.';

  @override
  String get backupRestoreFailed =>
      'Não foi possível restaurar o backup. Nada mudou.';

  @override
  String get settingsSectionAbout => 'Sobre';

  @override
  String get settingsPrivacy => 'Privacidade';

  @override
  String get settingsPrivacyHint =>
      'Sem conta, sem anúncios. Suas rotinas ficam neste dispositivo.';

  @override
  String get settingsVersion => 'Versão';

  @override
  String get settingsLicenses => 'Licenças de código aberto';
}
