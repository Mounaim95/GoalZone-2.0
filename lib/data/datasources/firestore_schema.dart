/// Firestore Collections Schema for GoalZone
///
/// This file documents the database structure.
/// It is not executed — it serves as reference.

class FirestoreSchema {
  // Collection names
  static const String users = 'users';
  static const String news = 'news';
  static const String admins = 'admins';
  static const String config = 'admin/config';

  /*
  ============================================
  COLLECTION: users/{uid}
  ============================================
  {
    name: string,
    email: string,
    photoUrl: string | null,
    favoriteTeams: string[],
    favoriteLeagues: string[],
    favoriteMatches: string[],
    notificationSettings: {
      matchStart: bool,
      goals: bool,
      finalResult: bool,
      news: bool
    },
    fcmTokens: string[],
    createdAt: timestamp,
    lastLogin: timestamp | null
  }

  ============================================
  COLLECTION: news/{autoId}
  ============================================
  {
    title: string,
    description: string | null,
    content: string | null,
    imageUrl: string | null,
    category: string,  // كرة القدم، كرة السلة، التنس، فورمولا 1، تحليلات
    source: string | null,
    author: string | null,
    publishedAt: timestamp,
    url: string | null
  }

  ============================================
  COLLECTION: admins/{uid}
  ============================================
  {
    role: 'admin' | 'editor',
    name: string,
    createdAt: timestamp
  }
  */
}
