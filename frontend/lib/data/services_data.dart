import 'package:flutter/material.dart';

import '../models/barber_service.dart';

const List<BarberService> servicesData = [
  BarberService(
    name: 'Coupe de cheveux',
    description: 'Coupe personnalisee avec finition propre et contour precis.',
    price: '20 \$',
    icon: Icons.content_cut,
  ),
  BarberService(
    name: 'Coupe plus barbe avec lame',
    description: 'Coupe complete avec taille de barbe et finition a la lame.',
    price: '30 \$',
    icon: Icons.cut,
  ),
  BarberService(
    name: 'Coupe plus barbe avec clipper',
    description: 'Coupe de cheveux et barbe travaillee a la tondeuse.',
    price: '25 \$',
    icon: Icons.face_retouching_natural,
  ),
  BarberService(
    name: 'Supplement',
    description: 'Supplement applicable selon la complexite ou le service demande.',
    price: '+5 \$',
    icon: Icons.add_circle_outline,
  ),
  BarberService(
    name: 'Barbe a la lame avec serviette',
    description: 'Rasage ou finition de barbe a la lame avec serviette chaude.',
    price: '15 \$',
    icon: Icons.spa,
  ),
  BarberService(
    name: 'Barbe au clipper',
    description: 'Taille et finition de barbe a la tondeuse.',
    price: '10 \$',
    icon: Icons.electric_moped,
  ),
  BarberService(
    name: 'Enfants de 0 a 12 ans',
    description: 'Coupe adaptee aux enfants avec finition propre.',
    price: '15 \$',
    icon: Icons.child_care,
  ),
];
