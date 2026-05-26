import 'package:flutter/material.dart';
import '../models/exercise.dart';

// ─── Vídeos curados de canales aprobados ───
// Comentado el canal junto a cada link. Si alguno cae, cambia solo la URL.

// PILATES — Fit With Coco / Move With Nicole
const WorkoutBlock pilatesBlock = WorkoutBlock(
  id: 'pilates',
  name: 'Pilates',
  subtitle: 'Mobility · Core · Postura',
  icon: Icons.self_improvement,
  color: Colors.pinkAccent,
  exercises: [
    Exercise(
      id: 'pilates_full_body',
      name: 'Full Body Pilates',
      duration: '25 min · Fit With Coco',
      videoUrl: 'https://www.youtube.com/watch?v=K56Z12XNQ5c',
    ),
    Exercise(
      id: 'pilates_core_posture',
      name: 'Core & Postura',
      duration: '15 min · Move With Nicole',
      videoUrl: 'https://www.youtube.com/watch?v=lCg_gh_fppI',
    ),
    Exercise(
      id: 'pilates_mobility_flow',
      name: 'Mobility Flow',
      duration: '10 min · Move With Nicole',
      videoUrl: 'https://www.youtube.com/watch?v=JyxzYFqhenI',
    ),
    Exercise(
      id: 'pilates_glutes_activation',
      name: 'Glute Activation Pilates',
      duration: '12 min · Fit With Coco',
      videoUrl: 'https://www.youtube.com/watch?v=eOFp4WrPiKE',
    ),
    Exercise(
      id: 'pilates_elongacion',
      name: 'Elongación cuerpo entero',
      duration: '8 min · Move With Nicole',
      videoUrl: 'https://www.youtube.com/watch?v=Tt03IIPRkmI',
    ),
  ],
);

// UPPER — Jeremy Ethier / ATHLEAN-X / MoveU
const WorkoutBlock upperBlock = WorkoutBlock(
  id: 'upper',
  name: 'Upper Body',
  subtitle: 'Espalda · Hombros · Postura',
  icon: Icons.fitness_center,
  color: Colors.orangeAccent,
  exercises: [
    Exercise(
      id: 'upper_face_pull',
      name: 'Face Pull (técnica)',
      duration: '3 x 15 · ATHLEAN-X',
      videoUrl: 'https://www.youtube.com/watch?v=eIq5CB9JfKE',
    ),
    Exercise(
      id: 'upper_row_db',
      name: 'Row mancuerna',
      duration: '3 x 12 · Jeremy Ethier',
      videoUrl: 'https://www.youtube.com/watch?v=roCP6wCXPqo',
    ),
    Exercise(
      id: 'upper_shoulder_press',
      name: 'Shoulder Press',
      duration: '3 x 10 · Jeremy Ethier',
      videoUrl: 'https://www.youtube.com/watch?v=qEwKCR5JCog',
    ),
    Exercise(
      id: 'upper_band_pullapart',
      name: 'Band Pull Apart',
      duration: '3 x 20 · ATHLEAN-X',
      videoUrl: 'https://www.youtube.com/watch?v=fIWP-FRFNU0',
    ),
    Exercise(
      id: 'upper_thoracic_mobility',
      name: 'Movilidad torácica',
      duration: '5 min · MoveU',
      videoUrl: 'https://www.youtube.com/watch?v=2HU6jHHe-jw',
    ),
  ],
);

// LOWER — Squat University / Renaissance Periodization / Fit With Coco
const WorkoutBlock lowerBlock = WorkoutBlock(
  id: 'lower',
  name: 'Lower Body',
  subtitle: 'Glúteo · Piernas atléticas',
  icon: Icons.directions_run,
  color: Colors.deepPurpleAccent,
  exercises: [
    Exercise(
      id: 'lower_glute_bridge',
      name: 'Hip Thrust / Glute Bridge',
      duration: '4 x 12 · Renaissance Periodization',
      videoUrl: 'https://www.youtube.com/watch?v=LM8XHLYJoYs',
    ),
    Exercise(
      id: 'lower_goblet_squat',
      name: 'Goblet Squat (técnica)',
      duration: '4 x 8 · Squat University',
      videoUrl: 'https://www.youtube.com/watch?v=MeIiIdhvXT4',
    ),
    Exercise(
      id: 'lower_rdl',
      name: 'Romanian Deadlift',
      duration: '4 x 8 · Jeremy Ethier',
      videoUrl: 'https://www.youtube.com/watch?v=jEy_czb3RKA',
    ),
    Exercise(
      id: 'lower_step_up',
      name: 'Step Up con mancuerna',
      duration: '3 x 10 por pierna · Jeremy Ethier',
      videoUrl: 'https://www.youtube.com/watch?v=WCFCdxzFBa4',
    ),
    Exercise(
      id: 'lower_ankle_stability',
      name: 'Estabilidad tobillo',
      duration: '2 x 30 seg · Squat University',
      videoUrl: 'https://www.youtube.com/watch?v=fbiUVtH7Y9Q',
    ),
    Exercise(
      id: 'lower_clamshell',
      name: 'Clamshell (banda)',
      duration: '3 x 15 lado · Fit With Coco',
      videoUrl: 'https://www.youtube.com/watch?v=oUMFNVktt-Y',
    ),
  ],
);

// SWIMMING — sets propios, técnica
const WorkoutBlock swimmingBlock = WorkoutBlock(
  id: 'swim',
  name: 'Swimming',
  subtitle: 'Técnica · Resistencia suave',
  icon: Icons.pool,
  color: Colors.cyan,
  exercises: [
    Exercise(
      id: 'swim_200_easy',
      name: '200m Easy Swim',
      duration: 'Respiración relajada',
      videoUrl: 'https://www.youtube.com/watch?v=uiI6Z_0Q2Io',
    ),
    Exercise(
      id: 'swim_4x25_tech',
      name: '4x25 Technique',
      duration: 'Postura + brazada',
      videoUrl: 'https://www.youtube.com/watch?v=SONx52cyltI',
    ),
    Exercise(
      id: 'swim_breath',
      name: 'Técnica respiración bilateral',
      duration: '4 x 25m',
      videoUrl: 'https://www.youtube.com/watch?v=GE0qsAycDOQ',
    ),
    Exercise(
      id: 'swim_4x50_pace',
      name: '4x50 Controlled Pace',
      duration: 'Ritmo constante',
      videoUrl: 'https://www.youtube.com/watch?v=Cgy6bP5K6xE',
    ),
    Exercise(
      id: 'swim_kick',
      name: 'Patada con tabla',
      duration: '4 x 25m',
      videoUrl: 'https://www.youtube.com/watch?v=lYGVECC5e0Q',
    ),
  ],
);

// TENNIS — calentamiento + sesión + recovery activo
const WorkoutBlock tennisBlock = WorkoutBlock(
  id: 'tennis',
  name: 'Tenis',
  subtitle: 'Sesión + movilidad específica',
  icon: Icons.sports_tennis,
  color: Colors.lightGreen,
  exercises: [
    Exercise(
      id: 'tennis_warmup',
      name: 'Calentamiento dinámico',
      duration: '8 min · MoveU',
      videoUrl: 'https://www.youtube.com/watch?v=2HU6jHHe-jw',
    ),
    Exercise(
      id: 'tennis_session',
      name: 'Partido / sesión técnica',
      duration: '60-90 min',
      videoUrl: 'https://www.youtube.com/watch?v=hN8mRT5q4Co',
    ),
    Exercise(
      id: 'tennis_shoulder_mobility',
      name: 'Movilidad hombro post-partido',
      duration: '5 min · MoveU',
      videoUrl: 'https://www.youtube.com/watch?v=fIWP-FRFNU0',
    ),
    Exercise(
      id: 'tennis_hip_mobility',
      name: 'Cadera + glúteo recovery',
      duration: '5 min · Squat University',
      videoUrl: 'https://www.youtube.com/watch?v=43t_g2GgGYU',
    ),
  ],
);

// RECOVERY — Move With Nicole / Squat University / Fit With Coco
const WorkoutBlock recoveryBlock = WorkoutBlock(
  id: 'recovery',
  name: 'Recovery',
  subtitle: 'Sueño · Movilidad · Wellness',
  icon: Icons.favorite,
  color: Colors.redAccent,
  exercises: [
    Exercise(
      id: 'recovery_cat_cow',
      name: 'Cat-Cow',
      duration: '2 x 10 · Move With Nicole',
      videoUrl: 'https://www.youtube.com/watch?v=kqnua4rHVVA',
    ),
    Exercise(
      id: 'recovery_thoracic',
      name: 'Thoracic Rotation',
      duration: '2 x 8 lado · MoveU',
      videoUrl: 'https://www.youtube.com/watch?v=2HU6jHHe-jw',
    ),
    Exercise(
      id: 'recovery_9090',
      name: '90/90 Hip Switch',
      duration: '2 x 8 lado · Squat University',
      videoUrl: 'https://www.youtube.com/watch?v=43t_g2GgGYU',
    ),
    Exercise(
      id: 'recovery_fascia',
      name: 'Fascia plantar (pelota)',
      duration: '2 min/pie · Squat University',
      videoUrl: 'https://www.youtube.com/watch?v=4BOTvaRaDjI',
    ),
    Exercise(
      id: 'recovery_breath',
      name: 'Respiración 4-7-8',
      duration: '5 min · wellness',
      videoUrl: 'https://www.youtube.com/watch?v=YRPh_GaiL8s',
    ),
    Exercise(
      id: 'recovery_stretching',
      name: 'Stretching post-sesión',
      duration: '10 min · Move With Nicole',
      videoUrl: 'https://www.youtube.com/watch?v=Tt03IIPRkmI',
    ),
  ],
);

const List<WorkoutBlock> allBlocks = [
  pilatesBlock,
  upperBlock,
  lowerBlock,
  swimmingBlock,
  tennisBlock,
  recoveryBlock,
];

/// Reparto semanal:
/// Lun=Pilates, Mar=Upper, Mié=Lower, Jue=Swimming, Vie=Pilates, Sáb=Tenis, Dom=Recovery
WorkoutBlock blockOfDay(int weekday) {
  switch (weekday) {
    case 1:
      return pilatesBlock;
    case 2:
      return upperBlock;
    case 3:
      return lowerBlock;
    case 4:
      return swimmingBlock;
    case 5:
      return pilatesBlock;
    case 6:
      return tennisBlock;
    case 7:
    default:
      return recoveryBlock;
  }
}
