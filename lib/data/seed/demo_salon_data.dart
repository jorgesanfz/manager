import '../models/appointment.dart';
import '../models/client.dart';
import '../models/product.dart';
import '../models/salon_service.dart';
import '../models/worker.dart';

class DemoSalonBundle {
  const DemoSalonBundle({
    required this.workers,
    required this.clients,
    required this.services,
    required this.products,
    required this.appointments,
  });

  final List<Worker> workers;
  final List<Client> clients;
  final List<SalonService> services;
  final List<Product> products;
  final List<Appointment> appointments;
}

class DemoSalonData {
  static DemoSalonBundle create({DateTime? referenceDate}) {
    final now = referenceDate ?? DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final workers = [
      const Worker(
        id: 'w-clara',
        name: 'Clara Navarro',
        phone: '+34 612 340 111',
        role: 'Directora · Colorista',
        colorValue: 0xFF3D5A4C, // Deep Sage
      ),
      const Worker(
        id: 'w-mateo',
        name: 'Mateo Soler',
        phone: '+34 622 891 204',
        role: 'Estilista Senior · Corte',
        colorValue: 0xFFB87D63, // Terracotta Clay
      ),
      const Worker(
        id: 'w-sofia',
        name: 'Sofía Vidal',
        phone: '+34 633 410 589',
        role: 'Peinados · Tratamientos',
        colorValue: 0xFF4F6D8A, // Calm Slate Blue
      ),
      const Worker(
        id: 'w-hugo',
        name: 'Hugo Serrano',
        phone: '+34 644 772 910',
        role: 'Barbería · Fade & Barba',
        colorValue: 0xFF7B638C, // Muted Plum
      ),
    ];

    final clients = [
      Client(
        id: 'c-elena',
        firstName: 'Elena',
        lastName: 'Martínez',
        phone: '+34 651 203 401',
        email: 'elena.martinez@example.com',
        hairNotes: 'Balayage rubio arena. Matiz 9.13 + 9.21 (20 min). Cabello fino.',
        createdAt: today.subtract(const Duration(days: 120)),
      ),
      Client(
        id: 'c-lucia',
        firstName: 'Lucía',
        lastName: 'Gómez',
        phone: '+34 662 491 812',
        email: 'lucia.gomez@example.com',
        hairNotes: 'Corte bob recto a la mandíbula. Prefiere secado natural sin plancha.',
        createdAt: today.subtract(const Duration(days: 90)),
      ),
      Client(
        id: 'c-carlos',
        firstName: 'Carlos',
        lastName: 'Ferrer',
        phone: '+34 677 118 223',
        email: 'carlos.f@example.com',
        hairNotes: 'Degradado medio a tijera arriba + perfilado de barba con toalla caliente.',
        createdAt: today.subtract(const Duration(days: 65)),
      ),
      Client(
        id: 'c-marta',
        firstName: 'Marta',
        lastName: 'Beltrán',
        phone: '+34 688 304 519',
        email: 'marta.beltran@example.com',
        hairNotes: 'Sensibilidad leve al amoniaco — usar siempre tinte sin amoniaco 6.0.',
        createdAt: today.subtract(const Duration(days: 50)),
      ),
      Client(
        id: 'c-pablo',
        firstName: 'Pablo',
        lastName: 'Ortega',
        phone: '+34 699 542 108',
        email: 'pablo.ortega@example.com',
        hairNotes: 'Corte clásico cada 4 semanas. Remolino frontal derecho.',
        createdAt: today.subtract(const Duration(days: 40)),
      ),
      Client(
        id: 'c-valeria',
        firstName: 'Valeria',
        lastName: 'Ruiz',
        phone: '+34 611 982 344',
        email: 'valeria.ruiz@example.com',
        hairNotes: 'Hidratación profunda de keratina trimestral. Pelo rizado 3A.',
        createdAt: today.subtract(const Duration(days: 30)),
      ),
      Client(
        id: 'c-david',
        firstName: 'David',
        lastName: 'Llorens',
        phone: '+34 629 102 778',
        email: 'david.llorens@example.com',
        hairNotes: 'Skin fade bajo + diseño de barba.',
        createdAt: today.subtract(const Duration(days: 15)),
      ),
      Client(
        id: 'c-paula',
        firstName: 'Paula',
        lastName: 'Ibarra',
        phone: '+34 635 764 902',
        email: 'paula.ibarra@example.com',
        hairNotes: 'Recogido para eventos. Prefiere ondas suaves.',
        createdAt: today.subtract(const Duration(days: 7)),
      ),
    ];

    final services = [
      const SalonService(
        id: 's-cut-woman',
        name: 'Corte & Peinado Mujer',
        category: ServiceCategory.cut,
        description: 'Diagnóstico capilar, lavado relajante, corte personalizado y brushing.',
        durationMinutes: 45,
        price: 38.0,
      ),
      const SalonService(
        id: 's-cut-man',
        name: 'Corte Caballero',
        category: ServiceCategory.cut,
        description: 'Corte a tijera o degradado con lavado y acabado.',
        durationMinutes: 30,
        price: 22.0,
      ),
      const SalonService(
        id: 's-balayage',
        name: 'Balayage & Matiz',
        category: ServiceCategory.color,
        description: 'Mechas a mano alzada con matiz personalizado y protección plex.',
        durationMinutes: 150,
        price: 115.0,
      ),
      const SalonService(
        id: 's-root-color',
        name: 'Color Raíz Sin Amoniaco',
        category: ServiceCategory.color,
        description: 'Cobertura completa de raíz con pigmentos botánicos.',
        durationMinutes: 60,
        price: 48.0,
      ),
      const SalonService(
        id: 's-gloss',
        name: 'Baño de Brillo Gloss',
        category: ServiceCategory.color,
        description: 'Reaviva el tono y aporta luminosidad espejo.',
        durationMinutes: 30,
        price: 28.0,
      ),
      const SalonService(
        id: 's-blowout',
        name: 'Brushing & Ondas',
        category: ServiceCategory.styling,
        description: 'Lavado nutritivo y peinado con ondas suaves o liso pulido.',
        durationMinutes: 30,
        price: 24.0,
      ),
      const SalonService(
        id: 's-updo',
        name: 'Recogido Evento',
        category: ServiceCategory.styling,
        description: 'Recogido o semirecogido personalizado para boda o evento.',
        durationMinutes: 60,
        price: 55.0,
      ),
      const SalonService(
        id: 's-keratin',
        name: 'Ritual Hidratación Keratina',
        category: ServiceCategory.treatment,
        description: 'Reconstrucción intensiva con vapor de ozono y masaje craneal.',
        durationMinutes: 45,
        price: 42.0,
      ),
      const SalonService(
        id: 's-beard',
        name: 'Arreglo de Barba Spa',
        category: ServiceCategory.beard,
        description: 'Perfilado a navaja, toalla caliente con eucalipto y aceite nutritivo.',
        durationMinutes: 30,
        price: 18.0,
      ),
    ];

    final products = [
      const Product(
        id: 'p-shampoo-sage',
        name: 'Champú Botánico Salvia 250ml',
        brand: 'Atelier Care',
        category: ProductCategory.shampoo,
        price: 24.0,
        stock: 12,
        description: 'Limpieza suave sin sulfatos para uso frecuente.',
      ),
      const Product(
        id: 'p-mask-silk',
        name: 'Mascarilla Reparadora Seda 200ml',
        brand: 'Atelier Care',
        category: ProductCategory.care,
        price: 32.0,
        stock: 2,
        lowStockThreshold: 3,
        description: 'Nutrición profunda para cabellos coloreados o secos.',
      ),
      const Product(
        id: 'p-oil-argan',
        name: 'Elixir Aceite de Argán 100ml',
        brand: 'Natura Pro',
        category: ProductCategory.care,
        price: 29.0,
        stock: 8,
        description: 'Brillo instantáneo y control del encrespamiento.',
      ),
      const Product(
        id: 'p-spray-salt',
        name: 'Bruma Texturizante Ondas 150ml',
        brand: 'Studio Line',
        category: ProductCategory.styling,
        price: 21.0,
        stock: 3,
        lowStockThreshold: 3,
        description: 'Acabado ligero con volumen natural.',
      ),
      const Product(
        id: 'p-wax-matte',
        name: 'Cera Mate Arcilla 75ml',
        brand: 'Barber Craft',
        category: ProductCategory.styling,
        price: 19.0,
        stock: 9,
        description: 'Fijación flexible sin residuos ni brillo.',
      ),
      const Product(
        id: 'p-brush-paddle',
        name: 'Cepillo Bambú Desenredante',
        brand: 'Atelier Tools',
        category: ProductCategory.tools,
        price: 26.0,
        stock: 1,
        lowStockThreshold: 2,
        description: 'Púas suaves que protegen la fibra capilar.',
      ),
    ];

    DateTime at(int dayOffset, int hour, [int minute = 0]) {
      return today.add(Duration(days: dayOffset)).copyWith(
            hour: hour,
            minute: minute,
          );
    }

    final appointments = [
      Appointment(
        id: 'a-1',
        clientId: 'c-elena',
        workerId: 'w-clara',
        startTime: at(0, 9, 30),
        durationMinutes: 150,
        title: 'Balayage & Matiz',
        notes: 'Retocar contorno frontal, acabado ondas suaves.',
        serviceIds: const ['s-balayage'],
        totalPrice: 115.0,
        status: AppointmentStatus.completed,
      ),
      Appointment(
        id: 'a-2',
        clientId: 'c-lucia',
        workerId: 'w-mateo',
        startTime: at(0, 10, 0),
        durationMinutes: 45,
        title: 'Corte Bob',
        notes: 'Mantener largo a la mandíbula.',
        serviceIds: const ['s-cut-woman'],
        totalPrice: 38.0,
        status: AppointmentStatus.inProgress,
      ),
      Appointment(
        id: 'a-3',
        clientId: 'c-carlos',
        workerId: 'w-hugo',
        startTime: at(0, 10, 30),
        durationMinutes: 60,
        title: 'Corte + Barba Spa',
        notes: 'Toalla caliente de eucalipto.',
        serviceIds: const ['s-cut-man', 's-beard'],
        totalPrice: 40.0,
        status: AppointmentStatus.confirmed,
      ),
      Appointment(
        id: 'a-4',
        clientId: 'c-valeria',
        workerId: 'w-sofia',
        startTime: at(0, 11, 30),
        durationMinutes: 75,
        title: 'Ritual Keratina + Brushing',
        notes: 'Cabello rizado, usar difusor.',
        serviceIds: const ['s-keratin', 's-blowout'],
        totalPrice: 66.0,
        status: AppointmentStatus.confirmed,
      ),
      Appointment(
        id: 'a-5',
        clientId: 'c-marta',
        workerId: 'w-clara',
        startTime: at(0, 13, 0),
        durationMinutes: 90,
        title: 'Color Raíz + Gloss',
        notes: 'Sin amoniaco tono 6.0.',
        serviceIds: const ['s-root-color', 's-gloss'],
        totalPrice: 76.0,
        status: AppointmentStatus.scheduled,
      ),
      Appointment(
        id: 'a-6',
        clientId: 'c-pablo',
        workerId: 'w-mateo',
        startTime: at(0, 16, 0),
        durationMinutes: 30,
        title: 'Corte Caballero',
        serviceIds: const ['s-cut-man'],
        totalPrice: 22.0,
        status: AppointmentStatus.scheduled,
      ),
      Appointment(
        id: 'a-7',
        clientId: 'c-paula',
        workerId: 'w-sofia',
        startTime: at(0, 17, 0),
        durationMinutes: 60,
        title: 'Recogido Evento',
        notes: 'Trae horquillas doradas.',
        serviceIds: const ['s-updo'],
        totalPrice: 55.0,
        status: AppointmentStatus.confirmed,
      ),
      Appointment(
        id: 'a-8',
        clientId: 'c-david',
        workerId: 'w-hugo',
        startTime: at(0, 18, 0),
        durationMinutes: 60,
        title: 'Skin Fade + Barba',
        serviceIds: const ['s-cut-man', 's-beard'],
        totalPrice: 40.0,
        status: AppointmentStatus.scheduled,
      ),
      // Tomorrow & week appointments
      Appointment(
        id: 'a-9',
        clientId: 'c-lucia',
        workerId: 'w-clara',
        startTime: at(1, 10, 0),
        durationMinutes: 60,
        title: 'Color Raíz Sin Amoniaco',
        serviceIds: const ['s-root-color'],
        totalPrice: 48.0,
        status: AppointmentStatus.confirmed,
      ),
      Appointment(
        id: 'a-10',
        clientId: 'c-elena',
        workerId: 'w-sofia',
        startTime: at(1, 12, 0),
        durationMinutes: 45,
        title: 'Ritual Hidratación Keratina',
        serviceIds: const ['s-keratin'],
        totalPrice: 42.0,
        status: AppointmentStatus.scheduled,
      ),
      Appointment(
        id: 'a-11',
        clientId: 'c-carlos',
        workerId: 'w-hugo',
        startTime: at(2, 11, 0),
        durationMinutes: 30,
        title: 'Arreglo de Barba Spa',
        serviceIds: const ['s-beard'],
        totalPrice: 18.0,
        status: AppointmentStatus.scheduled,
      ),
      Appointment(
        id: 'a-12',
        clientId: 'c-marta',
        workerId: 'w-mateo',
        startTime: at(-1, 11, 0),
        durationMinutes: 45,
        title: 'Corte & Peinado Mujer',
        serviceIds: const ['s-cut-woman'],
        totalPrice: 38.0,
        status: AppointmentStatus.completed,
      ),
    ];

    return DemoSalonBundle(
      workers: workers,
      clients: clients,
      services: services,
      products: products,
      appointments: appointments,
    );
  }
}
