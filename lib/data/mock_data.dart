
class User {
  final String id;
  final String name;
  final String imageUrl;
  final bool isOnline;
  final String liveRoomName;

  User({
    required this.id,
    required this.name,
    required this.imageUrl,
    this.isOnline = false,
    required this.liveRoomName,
  });
}

final List<User> mockUsers = [
  User(
    id: '1',
    name: 'Liliya',
    imageUrl: 'https://picsum.photos/seed/picsum/400/600',
    isOnline: true,
    liveRoomName: "Liliya's live room",
  ),
  User(
    id: '2',
    name: 'Jenny',
    imageUrl: 'https://picsum.photos/seed/jenny/400/600',
    isOnline: true,
    liveRoomName: 'Have fun together',
  ),
  User(
    id: '3',
    name: 'Lucy',
    imageUrl: 'https://picsum.photos/seed/lucy/400/600',
    isOnline: true,
    liveRoomName: "Lucy's live room",
  ),
  User(
    id: '4',
    name: 'Jack',
    imageUrl: 'https://picsum.photos/seed/jack/400/600',
    isOnline: true,
    liveRoomName: "Jack's live room",
  ),
  User(
    id: '5',
    name: 'Sara',
    imageUrl: 'https://picsum.photos/seed/sara/400/600',
    isOnline: false,
    liveRoomName: "Sara's cozy corner",
  ),
  User(
    id: '6',
    name: 'Mike',
    imageUrl: 'https://picsum.photos/seed/mike/400/600',
    isOnline: true,
    liveRoomName: 'Gaming w/ Mike',
  ),
    User(
    id: '7',
    name: 'Isabella',
    imageUrl: 'https://picsum.photos/seed/isabella/400/600',
    isOnline: true,
    liveRoomName: 'Singing vibes',
  ),
  User(
    id: '8',
    name: 'David',
    imageUrl: 'https://picsum.photos/seed/david/400/600',
    isOnline: false,
    liveRoomName: 'Chill streams',
  ),
];
