class Strings {
  String currentLang = 'es';

  // singleton
  static final Strings _instance = Strings._internal();

  factory Strings() => _instance;

  Strings._internal();

  String createForm(String model) {
    switch (model) {
      case 'Worker':
        return createWorker[currentLang]!;
      case 'Client':
        return createClient[currentLang]!;
      case 'Event':
        return createEvent[currentLang]!;
      default:
        return '';
    }
  }

  static const Map<String, String> createWorker = {
    'en': 'Create Worker',
    'es': 'Registrar trabajador'
  };
  static const Map<String, String> createClient = {
    'en': 'Create Client',
    'es': 'Registrar cliente'
  };
  static const Map<String, String> createEvent = {
    'en': 'Create Event',
    'es': 'Registrar evento'
  };

  static const Map<String, dynamic> workerFields = {
    'phone': {
      'en': 'Phone',
      'es': 'Teléfono',
    },
    'name': {
      'en': 'Name',
      'es': 'Nombre',
    },
    'color': {
      'en': 'Color',
      'es': 'Color',
    },
  };

  static const Map<String, dynamic> clientFields = {
    'name': {
      'en': 'Name',
      'es': 'Nombre',
    },
    'lastName': {
      'en': 'Last Name',
      'es': 'Apellido',
    },
    'phone': {
      'en': 'Phone',
      'es': 'Teléfono',
    },
  };

  static const Map<String, dynamic> eventFields = {
    'client': {
      'en': 'Client',
      'es': 'Cliente',
    },
    'worker': {
      'en': 'Worker',
      'es': 'Trabajador',
    },
    'date': {
      'en': 'Date',
      'es': 'Fecha',
    },
    'duration': {
      'en': 'Duration',
      'es': 'Duración',
    },
    'title': {
      'en': 'Title',
      'es': 'Título',
    },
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
      'title': {'en': "Services & Products", 'es': "Servicios"}
    },
    {
      'key': 'clients',
      'title': {'en': "Clients", 'es': "Clientes"}
    }
  };

  String getTitleString(String key) {
    final menu = homeTabContent.firstWhere((element) => element['key'] == key);
    return menu['title'][currentLang];
  }

  String getLangTitle(String key) {
    switch (key) {
      case 'createWorker':
        return createWorker[currentLang]!;
      case 'createClient':
        return createClient[currentLang]!;
      case 'createEvent':
        return createEvent[currentLang]!;
      default:
        return '';
    }
  }

  String getLangField(String key, String field) {
    switch (key) {
      case 'workerFields':
        return workerFields[field][currentLang];
      case 'clientFields':
        return clientFields[field][currentLang];
      case 'eventFields':
        return eventFields[field][currentLang];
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
