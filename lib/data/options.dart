/// Static option lists for the preferences form, ported from the web app.

const List<String> kOccasions = [
  'Birthday',
  'Wedding',
  'Engagement / Introduction',
  'Naming Ceremony (Ìsomọlórúkọ)',
  'Housewarming',
  'Graduation',
  'Ileya / Eid al-Adha',
  'Ramadan / Eid al-Fitr',
  'Christmas',
  "Valentine's Day",
  'Baby Shower',
  'New Job / Promotion',
  'Condolence / Bereavement',
];

const List<String> kRelationships = [
  'Spouse / Partner',
  'Parent',
  'Sibling',
  'Child',
  'Friend',
  'Colleague',
  'Boss',
  'Client',
];

const List<String> kAgeGroups = [
  'Child',
  'Teen',
  'Young Adult',
  'Adult',
  'Elder',
];

const List<String> kGenders = ['Female', 'Male', 'Non-binary'];

/// value -> label
const Map<String, String> kBudgets = {
  'low': 'Low (≤ ₦25k)',
  'medium': 'Medium (₦25k–₦80k)',
  'high': 'High (₦80k+)',
};

const Map<String, String> kReligions = {
  'islam': 'Islam (Halal-friendly)',
  'christian': 'Christian',
  'traditional': 'Traditional',
};

const Map<String, String> kCultures = {
  'yoruba': 'Yorùbá',
  'igbo': 'Igbo',
  'hausa': 'Hausa',
};

const Map<String, String> kRegions = {
  'southwest': 'Southwest (Lagos, Ogun, Oyo, Osun, Ondo, Ekiti)',
  'southsouth': 'South-South',
  'southeast': 'Southeast',
  'northcentral': 'North Central',
  'northeast': 'Northeast',
  'northwest': 'Northwest',
};

/// [label, emoji]
const List<List<String>> kInterests = [
  ['Tech', '💻'],
  ['Fashion', '👗'],
  ['Foodie', '🍛'],
  ['Beauty', '💄'],
  ['Sports', '⚽'],
  ['Music', '🎶'],
  ['Books', '📚'],
  ['Home Decor', '🏠'],
  ['Traditional', '🪘'],
  ['Religious', '🕊️'],
  ['Travel', '🧳'],
  ['Fitness', '🏋🏽'],
  ['Parenting', '👶'],
  ['Academics', '🎓'],
  ['Business', '💼'],
  ['Romance', '💞'],
  ['Art', '🎨'],
  ['Practical', '🧰'],
];

const List<List<String>> kPersonality = [
  ['Reserved', '🙂'],
  ['Outgoing', '🤩'],
  ['Practical', '🧰'],
  ['Luxury', '💎'],
  ['Sentimental', '💖'],
  ['Eco-conscious', '🌿'],
];

/// Sort options for the results list.
enum SortMode { score, budget, alpha }

/// Delivery filter.
enum DeliveryFilter { any, digital, physical }
