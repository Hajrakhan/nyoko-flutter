class UnreadNotifications {
  final int? userUnreadChats;
  final int? userUnreadNotifications;
  final int? photographerUnreadChats;
  final int? photographerUnreadNotifications;

  UnreadNotifications({
    this.userUnreadChats,
    this.userUnreadNotifications,
    this.photographerUnreadChats,
    this.photographerUnreadNotifications,
  });

  // Factory method to create an instance from JSON
  factory UnreadNotifications.fromJson(Map<String, dynamic> json) {
    return UnreadNotifications(
      userUnreadChats: json['user_unread_chats'],
      userUnreadNotifications: json['user_unread_notifications'],
      photographerUnreadChats: json['photographer_unread_chats'],
      photographerUnreadNotifications:
          json['photographer_unread_notifications'],
    );
  }

  // Method to convert the instance back to JSON
  Map<String, dynamic> toJson() {
    return {
      'user_unread_chats': userUnreadChats,
      'user_unread_notifications': userUnreadNotifications,
      'photographer_unread_chats': photographerUnreadChats,
      'photographer_unread_notifications': photographerUnreadNotifications,
    };
  }
}
