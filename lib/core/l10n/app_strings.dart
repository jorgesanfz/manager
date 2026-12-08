import '../../data/models/appointment.dart';
import '../../data/models/product.dart';
import '../../data/models/salon_service.dart';

class AppStrings {
  const AppStrings(this.lang);

  final String lang;
  bool get isEs => lang == 'es';

  String t(String es, String en) => isEs ? es : en;

  // Navigation
  String get navAgenda => t('Agenda', 'Schedule');
  String get navClients => t('Clientes', 'Clients');
  String get navWorkers => t('Equipo', 'Stylists');
  String get navCatalog => t('Catálogo', 'Catalog');
  String get navSettings => t('Ajustes', 'Settings');

  // Short mobile indexed nav labels
  String get navShortAgenda => t('HOY', 'NOW');
  String get navShortClients => t('CLI', 'CLI');
  String get navShortWorkers => t('EQP', 'TEAM');
  String get navShortCatalog => t('CAT', 'MENU');
  String get navShortSettings => t('CFG', 'SET');

  // Kinetic Mono / Quick-Pad labels
  String get quickPadTitle => t('RESERVA · QUÉ Y QUIÉN', 'BOOKING · WHAT & WHO');
  String get dateAndTime => t('FECHA Y HORA', 'DATE & TIME');
  String get treatmentsLabel => t('TRATAMIENTOS', 'TREATMENTS');
  String get todayShort => t('HOY', 'TDY');
  String get tomorrowShort => t('MAÑ', 'TMR');
  String get busySlot => t('OCUP.', 'BUSY');
  String get stagedSlotHint =>
      t('Toca cualquier hueco en el calendario', 'Tap any open slot on the calendar');
  String get monthViewToggle => t('MES', 'MONTH');
  String get twoWeeksLabel => t('2 SEMANAS', '2 WEEKS');
  String get fitsSlot => t('CABE', 'FITS');
  String get selectedSlotTag => t('SELECCIONADO', 'SELECTED');
  String get noFitToday =>
      t('No cabe este servicio hoy', 'No gap fits this treatment today');
  String get jumpNextFit => t('IR AL SIGUIENTE HUECO', 'JUMP TO NEXT FIT');
  String get anyStylist => t('CUALQUIERA', 'ANY');
  String get quickBook => t('CITA RÁPIDA', 'QUICK BOOK');
  String get cashRegister => t('CAJA', 'CHECKOUT');
  String get freeSlot => t('HUECO LIBRE', 'OPEN SLOT');
  String get nextFree => t('SIG. HUECO', 'NEXT FREE');
  String get nowLabel => t('AHORA', 'NOW');
  String get nextLabel => t('SIGUIENTE', 'NEXT');
  String get reserveAction => t('RESERVAR', 'BOOK');
  String get timetableMode => t('MATRIZ', 'MATRIX');
  String get gridMode => t('COLUMNAS', 'GRID');
  String get bookedFeedback => t('Cita reservada', 'Appointment booked');
  String get todayCheckoutTitle => t('Caja del día', 'Daily checkout');
  String get pendingCheckout => t('Pendientes de cobro', 'Pending checkout');
  String get collectedToday => t('Cobrado hoy', 'Collected today');
  String get markPaid => t('COBRAR', 'CHARGE');
  String get allSettled => t('Todo cobrado por hoy', 'All appointments settled');

  // Common actions
  String get save => t('Guardar', 'Save');
  String get cancel => t('Cancelar', 'Cancel');
  String get delete => t('Eliminar', 'Delete');
  String get edit => t('Editar', 'Edit');
  String get close => t('Cerrar', 'Close');
  String get add => t('Añadir', 'Add');
  String get today => t('Hoy', 'Today');
  String get all => t('Todos', 'All');
  String get search => t('Buscar...', 'Search...');
  String get confirm => t('Confirmar', 'Confirm');
  String get requiredField => t('Campo obligatorio', 'Required field');
  String get invalidNumber => t('Número no válido', 'Invalid number');

  // Agenda
  String get newAppointment => t('Nueva cita', 'New booking');
  String get editAppointment => t('Editar cita', 'Edit booking');
  String get appointmentDetails => t('Detalle de cita', 'Appointment details');
  String get dayView => t('Día', 'Day');
  String get weekView => t('Semana', 'Week');
  String get timelineView => t('Horarios', 'Timeline');
  String get listView => t('Lista', 'List');
  String get bookingsCount => t('Citas hoy', 'Bookings');
  String get estimatedRevenue => t('Ingresos est.', 'Est. revenue');
  String get activeStylists => t('Estilistas', 'Stylists');
  String get noAppointmentsDay =>
      t('No hay citas programadas para este día', 'No appointments for this day');
  String get tapToBookHint => t(
      'Toca un hueco libre o pulsa + para agendar una cita',
      'Tap an open slot or + to book an appointment');
  String get conflictWarning => t(
      'Este estilista ya tiene otra cita que coincide en ese horario.',
      'This stylist already has an overlapping booking at this time.');
  String get saveAnyway => t('Guardar igualmente', 'Save anyway');
  String get selectClient => t('Cliente', 'Client');
  String get selectStylist => t('Estilista', 'Stylist');
  String get selectServices => t('Servicios', 'Services');
  String get date => t('Fecha', 'Date');
  String get startTime => t('Hora de inicio', 'Start time');
  String get duration => t('Duración', 'Duration');
  String get price => t('Precio', 'Price');
  String get title => t('Título (opcional)', 'Title (optional)');
  String get notes => t('Notas', 'Notes');
  String get status => t('Estado', 'Status');
  String get noClientSelected =>
      t('Selecciona un cliente', 'Select a client');
  String get noWorkerSelected =>
      t('Selecciona un estilista', 'Select a stylist');
  String get quickNewClient => t('Nuevo cliente', 'Quick new client');
  String get deleteAppointmentConfirm => t(
      '¿Seguro que quieres eliminar esta cita?',
      'Are you sure you want to delete this appointment?');
  String get upcomingToday => t('Resumen del día', 'Day overview');
  String get selectAppointmentHint => t(
      'Selecciona una cita en el calendario para ver los detalles, cambiar estado o editar servicios.',
      'Select an appointment on the calendar to inspect details, update status, or edit services.');

  // Status labels
  String statusLabel(AppointmentStatus status) {
    return switch (status) {
      AppointmentStatus.scheduled => t('Programada', 'Scheduled'),
      AppointmentStatus.confirmed => t('Confirmada', 'Confirmed'),
      AppointmentStatus.inProgress => t('En curso', 'In progress'),
      AppointmentStatus.completed => t('Completada', 'Completed'),
      AppointmentStatus.cancelled => t('Cancelada', 'Cancelled'),
      AppointmentStatus.noShow => t('No asistió', 'No show'),
    };
  }

  String nextStatusAction(AppointmentStatus next) {
    return switch (next) {
      AppointmentStatus.confirmed => t('Confirmar cita', 'Confirm booking'),
      AppointmentStatus.inProgress => t('Iniciar servicio', 'Start service'),
      AppointmentStatus.completed => t('Completar y cobrar', 'Complete'),
      _ => statusLabel(next),
    };
  }

  // Clients
  String get newClient => t('Nuevo cliente', 'New client');
  String get editClient => t('Editar cliente', 'Edit client');
  String get firstName => t('Nombre', 'First name');
  String get lastName => t('Apellidos', 'Last name');
  String get phone => t('Teléfono', 'Phone');
  String get email => t('Email', 'Email');
  String get hairNotes =>
      t('Notas de cabello / Fórmula de color', 'Hair notes / Color formula');
  String get hairNotesHint => t(
      'Ej: Balayage 9.13, alergias, preferencias de corte...',
      'E.g. Balayage formula 9.13, allergies, cut preferences...');
  String get visitHistory => t('Historial de citas', 'Visit history');
  String get visits => t('Visitas', 'Visits');
  String get totalSpent => t('Total gastado', 'Total spent');
  String get bookForClient => t('Agendar cita', 'Book appointment');
  String get noClients => t('Aún no hay clientes', 'No clients yet');
  String get selectClientPrompt => t(
      'Selecciona un cliente para ver su ficha y fórmula capilar',
      'Select a client to view their profile and hair notes');
  String get deleteClientConfirm => t(
      '¿Eliminar este cliente de la agenda?',
      'Remove this client from the salon directory?');

  // Workers / Stylists
  String get newWorker => t('Nuevo estilista', 'New stylist');
  String get editWorker => t('Editar estilista', 'Edit stylist');
  String get workerName => t('Nombre completo', 'Full name');
  String get specialty => t('Especialidad / Puesto', 'Role / Specialty');
  String get specialtyHint =>
      t('Ej: Colorista, Estilista Senior, Barbero', 'E.g. Colorist, Senior Stylist, Barber');
  String get calendarColor => t('Color en agenda', 'Calendar color');
  String get activeStatus => t('Activo en agenda', 'Active on schedule');
  String get inactive => t('Inactivo', 'Inactive');
  String get noWorkers => t('Aún no hay estilistas', 'No stylists yet');
  String get stylistSchedule => t('Agenda del estilista', 'Stylist schedule');
  String get bookWithStylist => t('Cita con', 'Book with');
  String get deleteWorkerConfirm =>
      t('¿Eliminar este estilista?', 'Delete this stylist?');

  // Catalog (Services & Products)
  String get services => t('Servicios', 'Services');
  String get products => t('Productos', 'Products');
  String get newService => t('Nuevo servicio', 'New service');
  String get editService => t('Editar servicio', 'Edit service');
  String get newProduct => t('Nuevo producto', 'New product');
  String get editProduct => t('Editar producto', 'Edit product');
  String get serviceName => t('Nombre del servicio', 'Service name');
  String get productName => t('Nombre del producto', 'Product name');
  String get brand => t('Marca', 'Brand');
  String get category => t('Categoría', 'Category');
  String get description => t('Descripción', 'Description');
  String get durationMin => t('Duración (min)', 'Duration (min)');
  String get stock => t('Stock', 'Stock');
  String get lowStock => t('Stock bajo', 'Low stock');
  String get lowStockThreshold =>
      t('Aviso stock bajo (uds.)', 'Low stock alert (units)');
  String get inStock => t('En stock', 'In stock');
  String get noServices => t('No hay servicios creados', 'No services yet');
  String get noProducts => t('No hay productos en inventario', 'No products yet');

  String serviceCategoryLabel(ServiceCategory cat) {
    return switch (cat) {
      ServiceCategory.cut => t('Corte', 'Cut'),
      ServiceCategory.color => t('Color', 'Color'),
      ServiceCategory.styling => t('Peinado', 'Styling'),
      ServiceCategory.treatment => t('Tratamiento', 'Treatment'),
      ServiceCategory.beard => t('Barba', 'Beard'),
      ServiceCategory.other => t('Otro', 'Other'),
    };
  }

  String productCategoryLabel(ProductCategory cat) {
    return switch (cat) {
      ProductCategory.shampoo => t('Champú', 'Shampoo'),
      ProductCategory.care => t('Cuidado', 'Hair care'),
      ProductCategory.styling => t('Fijación', 'Styling'),
      ProductCategory.color => t('Coloración', 'Color'),
      ProductCategory.tools => t('Utensilios', 'Tools'),
    };
  }

  // Settings
  String get salonProfile => t('Perfil de la peluquería', 'Salon profile');
  String get salonName => t('Nombre del salón', 'Salon name');
  String get workingHours => t('Horario de apertura', 'Opening hours');
  String get opensAt => t('Apertura', 'Opens');
  String get closesAt => t('Cierre', 'Closes');
  String get appearance => t('Apariencia e idioma', 'Appearance & language');
  String get language => t('Idioma', 'Language');
  String get theme => t('Tema', 'Theme');
  String get themeLight => t('Claro', 'Light');
  String get themeDark => t('Oscuro', 'Dark');
  String get themeSystem => t('Sistema', 'System');
  String get dataManagement => t('Gestión de datos', 'Data management');
  String get loadDemoData => t('Cargar datos de ejemplo', 'Load demo salon data');
  String get loadDemoSubtitle => t(
      'Restaura estilistas, clientes, servicios, productos y citas de demostración.',
      'Restore sample stylists, clients, services, products, and bookings.');
  String get clearAllData => t('Vaciar todos los datos', 'Clear all data');
  String get clearAllSubtitle => t(
      'Elimina todos los registros locales para empezar desde cero.',
      'Remove all local records to start with a clean salon.');
  String get demoLoadedMsg =>
      t('Datos de ejemplo cargados', 'Demo data loaded');
  String get clearedMsg =>
      t('Todos los datos fueron eliminados', 'All data cleared');

  // Dates
  String weekdayFull(int weekday) {
    const es = [
      '',
      'Lunes',
      'Martes',
      'Miércoles',
      'Jueves',
      'Viernes',
      'Sábado',
      'Domingo',
    ];
    const en = [
      '',
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ];
    return isEs ? es[weekday] : en[weekday];
  }

  String weekdayShort(int weekday) {
    const es = ['', 'Lun', 'Mar', 'Mié', 'Jue', 'Vie', 'Sáb', 'Dom'];
    const en = ['', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return isEs ? es[weekday] : en[weekday];
  }

  String monthFull(int month) {
    const es = [
      '',
      'enero',
      'febrero',
      'marzo',
      'abril',
      'mayo',
      'junio',
      'julio',
      'agosto',
      'septiembre',
      'octubre',
      'noviembre',
      'diciembre',
    ];
    const en = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return isEs ? es[month] : en[month];
  }

  String formatLongDate(DateTime date) {
    if (isEs) {
      return '${weekdayFull(date.weekday)}, ${date.day} de ${monthFull(date.month)}';
    }
    return '${weekdayFull(date.weekday)}, ${monthFull(date.month)} ${date.day}';
  }

  String formatMonthYear(DateTime date) {
    final m = monthFull(date.month);
    final cap = '${m[0].toUpperCase()}${m.substring(1)}';
    return '$cap ${date.year}';
  }
}
