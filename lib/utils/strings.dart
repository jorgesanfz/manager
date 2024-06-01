class Strings {
  String currentLang = 'es';

  // singleton
  static final Strings _instance = Strings._internal();

  factory Strings() => _instance;

  Strings._internal();

  static const Map<String, String> createWorker = {
    'en': 'Create Worker',
    'es': 'Registrar trabajador'
  };
  static const Map<String, String> createClient = {
    'en': 'Create Client',
    'es': 'Registrar cliente'
  };
  static const Map<String, String> notifications = {
    'en': 'Notifications',
    'es': 'Notificaciones'
  };
  static const Map<String, String> createEvent = {
    'en': 'Create Event',
    'es': 'Registrar evento'
  };

  static const Map<String, dynamic> workerFields = {
    'en': {
      'Name': 'Name',
      'Phone': 'Phone',
    },
    'es': {
      'Name': 'Nombre',
      'Phone': 'Teléfono',
    }
  };

  static const Map<String, dynamic> clientFields = {
    'en': {
      'Name': 'Name',
      'Last Name': 'Last Name',
      'Phone': 'Phone',
    },
    'es': {
      'Name': 'Nombre',
      'Last Name': 'Apellido',
      'Phone': 'Teléfono',
    }
  };

  static const Map<String, dynamic> eventFields = {
    'en': {
      'Client': 'Client',
      'Worker': 'Worker',
      'Date': 'Date',
      'Location': 'Location',
    },
    'es': {
      'Client': 'Cliente',
      'Worker': 'Trabajador',
      'Date': 'Fecha',
      'Location': 'Ubicación',
    }
  };

  static const Set<Map<String, dynamic>> homeTabContent = {
    {
      'key': 'workers',
      'title': {'en': "Workers", 'es': "Trabajadores"}
    },
    {
      'key': 'settings',
      'title': {'en': "Settings", 'es': "Ajustes"}
    },
    {
      'key': 'events',
      'title': {'en': "Events", 'es': "Citas"}
    },
    {
      'key': 'services',
      'title': {'en': "Services & Products", 'es': "Servicios & Productos"}
    },
  };

  String getTitleString(String key) {
    final menu = homeTabContent.firstWhere((element) => element['key'] == key);
    return menu['title'][currentLang];
  }

  String getLangString(String key, String lang) {
    switch (key) {
      case 'createWorker':
        return createWorker[lang]!;
      case 'createClient':
        return createClient[lang]!;
      case 'notifications':
        return notifications[lang]!;
      case 'createEvent':
        return createEvent[lang]!;
      default:
        return '';
    }
  }

  String getLangField(String key, String field, String lang) {
    switch (key) {
      case 'workerFields':
        return workerFields[lang][field];
      case 'clientFields':
        return clientFields[lang][field];
      case 'eventFields':
        return eventFields[lang][field];
      default:
        return '';
    }
  }

  void changeLang(String lang) {
    if (lang == 'es' || lang == 'en') {
      currentLang = lang;
    }
  }

  String dayOfWeek(int day) {
    switch (day) {
      case 1:
        return 'Lunes';
      case 2:
        return 'Martes';
      case 3:
        return 'Miércoles';
      case 4:
        return 'Jueves';
      case 5:
        return 'Viernes';
      case 6:
        return 'Sábado';
      case 7:
        return 'Domingo';
      default:
        return '';
    }
  }

  String month(int month) {
    switch (month) {
      case 1:
        return 'Enero';
      case 2:
        return 'Febrero';
      case 3:
        return 'Marzo';
      case 4:
        return 'Abril';
      case 5:
        return 'Mayo';
      case 6:
        return 'Junio';
      case 7:
        return 'Julio';
      case 8:
        return 'Agosto';
      case 9:
        return 'Septiembre';
      case 10:
        return 'Octubre';
      case 11:
        return 'Noviembre';
      case 12:
        return 'Diciembre';
      default:
        return '';
    }
  }
}
