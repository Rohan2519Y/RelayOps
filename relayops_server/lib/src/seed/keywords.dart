/// Words that put a report in a category. Matching is on whole words, so each
/// form that should count is listed.
const categoryKeywords = <String, List<String>>{
  // Facility Team
  'maintenance': [
    'broken', 'repair', 'damaged', 'door', 'window', 'lock', 'furniture', //
    'chair', 'table', 'ceiling tile', 'paint', 'lift', 'elevator',
  ],
  'electrical': [
    'electric', 'electrical', 'electricity', 'power', 'socket', 'switch', //
    'wire', 'wires', 'wiring', 'spark', 'sparks', 'sparking', 'short circuit',
    'light', 'lights', 'bulb', 'fuse', 'breaker',
  ],
  'plumbing': [
    'water', 'leak', 'leaks', 'leaking', 'pipe', 'pipes', 'tap', 'toilet', //
    'drain', 'flood', 'flooding', 'flooded', 'clogged', 'sink', 'washroom',
  ],
  'hvac': [
    'ac', 'air conditioner', 'air conditioning', 'heating', 'heater', //
    'ventilation', 'cooling', 'thermostat', 'hvac', 'too hot', 'too cold',
  ],
  'cleaning': [
    'clean', 'cleaning', 'dirty', 'spill', 'spilled', 'spilt', 'garbage', //
    'trash', 'waste', 'dustbin', 'smell', 'stain', 'mess',
  ],
  // Both templates
  'security': [
    'security', 'theft', 'stolen', 'intruder', 'trespasser', 'fight', //
    'fighting', 'suspicious', 'weapon', 'knife', 'gun', 'harassment',
    'unattended bag', 'break-in',
  ],
  'medical': [
    'medical', 'injured', 'injury', 'hurt', 'bleeding', 'unconscious', //
    'fainted', 'faint', 'ambulance', 'doctor', 'first aid', 'sick', 'seizure',
    'heart attack', 'not breathing', 'burn', 'fracture', 'allergic',
  ],
  // Event Crew
  'crowd_control': [
    'crowd', 'crowded', 'overcrowded', 'queue', 'stampede', 'pushing', //
    'rush', 'blocked entrance', 'barricade',
  ],
  'resource_shortage': [
    'shortage', 'run out', 'ran out', 'running out', 'out of stock', //
    'no water', 'need more', 'not enough', 'empty',
  ],
  'logistics': [
    'delivery', 'transport', 'vehicle', 'equipment', 'chairs', 'tables', //
    'tent', 'supplies', 'vendor', 'setup', 'shuttle',
  ],
  'tech_support': [
    'mic', 'microphone', 'speaker', 'speakers', 'sound', 'projector', //
    'screen', 'wifi', 'wi-fi', 'internet', 'laptop', 'printer', 'audio',
  ],
};

/// Any of these makes a report critical, whatever its category.
const lifeSafetyWords = [
  'fire', 'smoke', 'unconscious', 'bleeding', 'weapon', 'gun', 'knife', //
  'gas leak', 'not breathing', 'explosion', 'electrocuted', 'heart attack',
  'collapsed', 'stampede', 'seizure',
];
