// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $UsersTable extends Users with TableInfo<$UsersTable, User> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UsersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usernameMeta = const VerificationMeta(
    'username',
  );
  @override
  late final GeneratedColumn<String> username = GeneratedColumn<String>(
    'username',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _passwordHashMeta = const VerificationMeta(
    'passwordHash',
  );
  @override
  late final GeneratedColumn<String> passwordHash = GeneratedColumn<String>(
    'password_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isAdminMeta = const VerificationMeta(
    'isAdmin',
  );
  @override
  late final GeneratedColumn<bool> isAdmin = GeneratedColumn<bool>(
    'is_admin',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_admin" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    username,
    name,
    passwordHash,
    isAdmin,
    active,
    deleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'users';
  @override
  VerificationContext validateIntegrity(
    Insertable<User> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('username')) {
      context.handle(
        _usernameMeta,
        username.isAcceptableOrUnknown(data['username']!, _usernameMeta),
      );
    } else if (isInserting) {
      context.missing(_usernameMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('password_hash')) {
      context.handle(
        _passwordHashMeta,
        passwordHash.isAcceptableOrUnknown(
          data['password_hash']!,
          _passwordHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_passwordHashMeta);
    }
    if (data.containsKey('is_admin')) {
      context.handle(
        _isAdminMeta,
        isAdmin.isAcceptableOrUnknown(data['is_admin']!, _isAdminMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  User map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return User(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      username: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}username'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      passwordHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}password_hash'],
      )!,
      isAdmin: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_admin'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
    );
  }

  @override
  $UsersTable createAlias(String alias) {
    return $UsersTable(attachedDatabase, alias);
  }
}

class User extends DataClass implements Insertable<User> {
  final String id;

  /// Lower case.
  final String username;
  final String name;
  final String passwordHash;
  final bool isAdmin;
  final bool active;

  /// Out of every list. What was recorded with it keeps its name.
  final bool deleted;
  const User({
    required this.id,
    required this.username,
    required this.name,
    required this.passwordHash,
    required this.isAdmin,
    required this.active,
    required this.deleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['username'] = Variable<String>(username);
    map['name'] = Variable<String>(name);
    map['password_hash'] = Variable<String>(passwordHash);
    map['is_admin'] = Variable<bool>(isAdmin);
    map['active'] = Variable<bool>(active);
    map['deleted'] = Variable<bool>(deleted);
    return map;
  }

  UsersCompanion toCompanion(bool nullToAbsent) {
    return UsersCompanion(
      id: Value(id),
      username: Value(username),
      name: Value(name),
      passwordHash: Value(passwordHash),
      isAdmin: Value(isAdmin),
      active: Value(active),
      deleted: Value(deleted),
    );
  }

  factory User.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return User(
      id: serializer.fromJson<String>(json['id']),
      username: serializer.fromJson<String>(json['username']),
      name: serializer.fromJson<String>(json['name']),
      passwordHash: serializer.fromJson<String>(json['passwordHash']),
      isAdmin: serializer.fromJson<bool>(json['isAdmin']),
      active: serializer.fromJson<bool>(json['active']),
      deleted: serializer.fromJson<bool>(json['deleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'username': serializer.toJson<String>(username),
      'name': serializer.toJson<String>(name),
      'passwordHash': serializer.toJson<String>(passwordHash),
      'isAdmin': serializer.toJson<bool>(isAdmin),
      'active': serializer.toJson<bool>(active),
      'deleted': serializer.toJson<bool>(deleted),
    };
  }

  User copyWith({
    String? id,
    String? username,
    String? name,
    String? passwordHash,
    bool? isAdmin,
    bool? active,
    bool? deleted,
  }) => User(
    id: id ?? this.id,
    username: username ?? this.username,
    name: name ?? this.name,
    passwordHash: passwordHash ?? this.passwordHash,
    isAdmin: isAdmin ?? this.isAdmin,
    active: active ?? this.active,
    deleted: deleted ?? this.deleted,
  );
  User copyWithCompanion(UsersCompanion data) {
    return User(
      id: data.id.present ? data.id.value : this.id,
      username: data.username.present ? data.username.value : this.username,
      name: data.name.present ? data.name.value : this.name,
      passwordHash: data.passwordHash.present
          ? data.passwordHash.value
          : this.passwordHash,
      isAdmin: data.isAdmin.present ? data.isAdmin.value : this.isAdmin,
      active: data.active.present ? data.active.value : this.active,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('User(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('name: $name, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('isAdmin: $isAdmin, ')
          ..write('active: $active, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, username, name, passwordHash, isAdmin, active, deleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is User &&
          other.id == this.id &&
          other.username == this.username &&
          other.name == this.name &&
          other.passwordHash == this.passwordHash &&
          other.isAdmin == this.isAdmin &&
          other.active == this.active &&
          other.deleted == this.deleted);
}

class UsersCompanion extends UpdateCompanion<User> {
  final Value<String> id;
  final Value<String> username;
  final Value<String> name;
  final Value<String> passwordHash;
  final Value<bool> isAdmin;
  final Value<bool> active;
  final Value<bool> deleted;
  final Value<int> rowid;
  const UsersCompanion({
    this.id = const Value.absent(),
    this.username = const Value.absent(),
    this.name = const Value.absent(),
    this.passwordHash = const Value.absent(),
    this.isAdmin = const Value.absent(),
    this.active = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UsersCompanion.insert({
    required String id,
    required String username,
    required String name,
    required String passwordHash,
    this.isAdmin = const Value.absent(),
    this.active = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       username = Value(username),
       name = Value(name),
       passwordHash = Value(passwordHash);
  static Insertable<User> custom({
    Expression<String>? id,
    Expression<String>? username,
    Expression<String>? name,
    Expression<String>? passwordHash,
    Expression<bool>? isAdmin,
    Expression<bool>? active,
    Expression<bool>? deleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (username != null) 'username': username,
      if (name != null) 'name': name,
      if (passwordHash != null) 'password_hash': passwordHash,
      if (isAdmin != null) 'is_admin': isAdmin,
      if (active != null) 'active': active,
      if (deleted != null) 'deleted': deleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UsersCompanion copyWith({
    Value<String>? id,
    Value<String>? username,
    Value<String>? name,
    Value<String>? passwordHash,
    Value<bool>? isAdmin,
    Value<bool>? active,
    Value<bool>? deleted,
    Value<int>? rowid,
  }) {
    return UsersCompanion(
      id: id ?? this.id,
      username: username ?? this.username,
      name: name ?? this.name,
      passwordHash: passwordHash ?? this.passwordHash,
      isAdmin: isAdmin ?? this.isAdmin,
      active: active ?? this.active,
      deleted: deleted ?? this.deleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (username.present) {
      map['username'] = Variable<String>(username.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (passwordHash.present) {
      map['password_hash'] = Variable<String>(passwordHash.value);
    }
    if (isAdmin.present) {
      map['is_admin'] = Variable<bool>(isAdmin.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UsersCompanion(')
          ..write('id: $id, ')
          ..write('username: $username, ')
          ..write('name: $name, ')
          ..write('passwordHash: $passwordHash, ')
          ..write('isAdmin: $isAdmin, ')
          ..write('active: $active, ')
          ..write('deleted: $deleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $UserPermissionsTable extends UserPermissions
    with TableInfo<$UserPermissionsTable, UserPermission> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserPermissionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Permission, String> permission =
      GeneratedColumn<String>(
        'permission',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Permission>($UserPermissionsTable.$converterpermission);
  @override
  List<GeneratedColumn> get $columns => [userId, permission];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_permissions';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserPermission> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {userId, permission};
  @override
  UserPermission map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserPermission(
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      permission: $UserPermissionsTable.$converterpermission.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}permission'],
        )!,
      ),
    );
  }

  @override
  $UserPermissionsTable createAlias(String alias) {
    return $UserPermissionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Permission, String, String> $converterpermission =
      const EnumNameConverter<Permission>(Permission.values);
}

class UserPermission extends DataClass implements Insertable<UserPermission> {
  final String userId;
  final Permission permission;
  const UserPermission({required this.userId, required this.permission});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['user_id'] = Variable<String>(userId);
    {
      map['permission'] = Variable<String>(
        $UserPermissionsTable.$converterpermission.toSql(permission),
      );
    }
    return map;
  }

  UserPermissionsCompanion toCompanion(bool nullToAbsent) {
    return UserPermissionsCompanion(
      userId: Value(userId),
      permission: Value(permission),
    );
  }

  factory UserPermission.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserPermission(
      userId: serializer.fromJson<String>(json['userId']),
      permission: $UserPermissionsTable.$converterpermission.fromJson(
        serializer.fromJson<String>(json['permission']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'userId': serializer.toJson<String>(userId),
      'permission': serializer.toJson<String>(
        $UserPermissionsTable.$converterpermission.toJson(permission),
      ),
    };
  }

  UserPermission copyWith({String? userId, Permission? permission}) =>
      UserPermission(
        userId: userId ?? this.userId,
        permission: permission ?? this.permission,
      );
  UserPermission copyWithCompanion(UserPermissionsCompanion data) {
    return UserPermission(
      userId: data.userId.present ? data.userId.value : this.userId,
      permission: data.permission.present
          ? data.permission.value
          : this.permission,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserPermission(')
          ..write('userId: $userId, ')
          ..write('permission: $permission')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(userId, permission);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserPermission &&
          other.userId == this.userId &&
          other.permission == this.permission);
}

class UserPermissionsCompanion extends UpdateCompanion<UserPermission> {
  final Value<String> userId;
  final Value<Permission> permission;
  final Value<int> rowid;
  const UserPermissionsCompanion({
    this.userId = const Value.absent(),
    this.permission = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  UserPermissionsCompanion.insert({
    required String userId,
    required Permission permission,
    this.rowid = const Value.absent(),
  }) : userId = Value(userId),
       permission = Value(permission);
  static Insertable<UserPermission> custom({
    Expression<String>? userId,
    Expression<String>? permission,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (userId != null) 'user_id': userId,
      if (permission != null) 'permission': permission,
      if (rowid != null) 'rowid': rowid,
    });
  }

  UserPermissionsCompanion copyWith({
    Value<String>? userId,
    Value<Permission>? permission,
    Value<int>? rowid,
  }) {
    return UserPermissionsCompanion(
      userId: userId ?? this.userId,
      permission: permission ?? this.permission,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (permission.present) {
      map['permission'] = Variable<String>(
        $UserPermissionsTable.$converterpermission.toSql(permission.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserPermissionsCompanion(')
          ..write('userId: $userId, ')
          ..write('permission: $permission, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<AccountKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<AccountKind>($AccountsTable.$converterkind);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    kind,
    name,
    phone,
    active,
    deleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(
    Insertable<Account> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: $AccountsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<AccountKind, String, String> $converterkind =
      const EnumNameConverter<AccountKind>(AccountKind.values);
}

class Account extends DataClass implements Insertable<Account> {
  final String id;
  final AccountKind kind;
  final String name;

  /// The number of a Vodafone Cash line, or of an agent.
  final String? phone;
  final bool active;

  /// Out of every list. What was recorded with it keeps its name.
  final bool deleted;
  const Account({
    required this.id,
    required this.kind,
    required this.name,
    this.phone,
    required this.active,
    required this.deleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['kind'] = Variable<String>($AccountsTable.$converterkind.toSql(kind));
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['active'] = Variable<bool>(active);
    map['deleted'] = Variable<bool>(deleted);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      kind: Value(kind),
      name: Value(name),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      active: Value(active),
      deleted: Value(deleted),
    );
  }

  factory Account.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<String>(json['id']),
      kind: $AccountsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      active: serializer.fromJson<bool>(json['active']),
      deleted: serializer.fromJson<bool>(json['deleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(
        $AccountsTable.$converterkind.toJson(kind),
      ),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
      'active': serializer.toJson<bool>(active),
      'deleted': serializer.toJson<bool>(deleted),
    };
  }

  Account copyWith({
    String? id,
    AccountKind? kind,
    String? name,
    Value<String?> phone = const Value.absent(),
    bool? active,
    bool? deleted,
  }) => Account(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    name: name ?? this.name,
    phone: phone.present ? phone.value : this.phone,
    active: active ?? this.active,
    deleted: deleted ?? this.deleted,
  );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      active: data.active.present ? data.active.value : this.active,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('active: $active, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, name, phone, active, deleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.active == this.active &&
          other.deleted == this.deleted);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<String> id;
  final Value<AccountKind> kind;
  final Value<String> name;
  final Value<String?> phone;
  final Value<bool> active;
  final Value<bool> deleted;
  final Value<int> rowid;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.active = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AccountsCompanion.insert({
    required String id,
    required AccountKind kind,
    required String name,
    this.phone = const Value.absent(),
    this.active = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       name = Value(name);
  static Insertable<Account> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<bool>? active,
    Expression<bool>? deleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (active != null) 'active': active,
      if (deleted != null) 'deleted': deleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  AccountsCompanion copyWith({
    Value<String>? id,
    Value<AccountKind>? kind,
    Value<String>? name,
    Value<String?>? phone,
    Value<bool>? active,
    Value<bool>? deleted,
    Value<int>? rowid,
  }) {
    return AccountsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      active: active ?? this.active,
      deleted: deleted ?? this.deleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $AccountsTable.$converterkind.toSql(kind.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('active: $active, ')
          ..write('deleted: $deleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CustomersTable extends Customers
    with TableInfo<$CustomersTable, Customer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CustomersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, phone, deleted];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'customers';
  @override
  VerificationContext validateIntegrity(
    Insertable<Customer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Customer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Customer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
    );
  }

  @override
  $CustomersTable createAlias(String alias) {
    return $CustomersTable(attachedDatabase, alias);
  }
}

class Customer extends DataClass implements Insertable<Customer> {
  final String id;
  final String name;
  final String? phone;

  /// Out of every list. What was recorded with it keeps its name.
  final bool deleted;
  const Customer({
    required this.id,
    required this.name,
    this.phone,
    required this.deleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['deleted'] = Variable<bool>(deleted);
    return map;
  }

  CustomersCompanion toCompanion(bool nullToAbsent) {
    return CustomersCompanion(
      id: Value(id),
      name: Value(name),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      deleted: Value(deleted),
    );
  }

  factory Customer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Customer(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      deleted: serializer.fromJson<bool>(json['deleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
      'deleted': serializer.toJson<bool>(deleted),
    };
  }

  Customer copyWith({
    String? id,
    String? name,
    Value<String?> phone = const Value.absent(),
    bool? deleted,
  }) => Customer(
    id: id ?? this.id,
    name: name ?? this.name,
    phone: phone.present ? phone.value : this.phone,
    deleted: deleted ?? this.deleted,
  );
  Customer copyWithCompanion(CustomersCompanion data) {
    return Customer(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Customer(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, phone, deleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Customer &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.deleted == this.deleted);
}

class CustomersCompanion extends UpdateCompanion<Customer> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> phone;
  final Value<bool> deleted;
  final Value<int> rowid;
  const CustomersCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CustomersCompanion.insert({
    required String id,
    required String name,
    this.phone = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name);
  static Insertable<Customer> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<bool>? deleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (deleted != null) 'deleted': deleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CustomersCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String?>? phone,
    Value<bool>? deleted,
    Value<int>? rowid,
  }) {
    return CustomersCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      deleted: deleted ?? this.deleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CustomersCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('deleted: $deleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MoneyOperationsTable extends MoneyOperations
    with TableInfo<$MoneyOperationsTable, MoneyOperation> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoneyOperationsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<OperationKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<OperationKind>($MoneyOperationsTable.$converterkind);
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _cancelsMeta = const VerificationMeta(
    'cancels',
  );
  @override
  late final GeneratedColumn<String> cancels = GeneratedColumn<String>(
    'cancels',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'UNIQUE REFERENCES money_operations (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, kind, at, userId, note, cancels];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'money_operations';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoneyOperation> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('cancels')) {
      context.handle(
        _cancelsMeta,
        cancels.isAcceptableOrUnknown(data['cancels']!, _cancelsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoneyOperation map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoneyOperation(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      kind: $MoneyOperationsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      cancels: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}cancels'],
      ),
    );
  }

  @override
  $MoneyOperationsTable createAlias(String alias) {
    return $MoneyOperationsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<OperationKind, String, String> $converterkind =
      const EnumNameConverter<OperationKind>(OperationKind.values);
}

class MoneyOperation extends DataClass implements Insertable<MoneyOperation> {
  final String id;
  final OperationKind kind;

  /// Milliseconds since 1970, UTC.
  final int at;

  /// Who recorded it.
  final String userId;
  final String? note;

  /// The operation this one undoes. Unique, so nothing is undone twice.
  final String? cancels;
  const MoneyOperation({
    required this.id,
    required this.kind,
    required this.at,
    required this.userId,
    this.note,
    this.cancels,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['kind'] = Variable<String>(
        $MoneyOperationsTable.$converterkind.toSql(kind),
      );
    }
    map['at'] = Variable<int>(at);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || cancels != null) {
      map['cancels'] = Variable<String>(cancels);
    }
    return map;
  }

  MoneyOperationsCompanion toCompanion(bool nullToAbsent) {
    return MoneyOperationsCompanion(
      id: Value(id),
      kind: Value(kind),
      at: Value(at),
      userId: Value(userId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      cancels: cancels == null && nullToAbsent
          ? const Value.absent()
          : Value(cancels),
    );
  }

  factory MoneyOperation.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoneyOperation(
      id: serializer.fromJson<String>(json['id']),
      kind: $MoneyOperationsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      at: serializer.fromJson<int>(json['at']),
      userId: serializer.fromJson<String>(json['userId']),
      note: serializer.fromJson<String?>(json['note']),
      cancels: serializer.fromJson<String?>(json['cancels']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'kind': serializer.toJson<String>(
        $MoneyOperationsTable.$converterkind.toJson(kind),
      ),
      'at': serializer.toJson<int>(at),
      'userId': serializer.toJson<String>(userId),
      'note': serializer.toJson<String?>(note),
      'cancels': serializer.toJson<String?>(cancels),
    };
  }

  MoneyOperation copyWith({
    String? id,
    OperationKind? kind,
    int? at,
    String? userId,
    Value<String?> note = const Value.absent(),
    Value<String?> cancels = const Value.absent(),
  }) => MoneyOperation(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    at: at ?? this.at,
    userId: userId ?? this.userId,
    note: note.present ? note.value : this.note,
    cancels: cancels.present ? cancels.value : this.cancels,
  );
  MoneyOperation copyWithCompanion(MoneyOperationsCompanion data) {
    return MoneyOperation(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      at: data.at.present ? data.at.value : this.at,
      userId: data.userId.present ? data.userId.value : this.userId,
      note: data.note.present ? data.note.value : this.note,
      cancels: data.cancels.present ? data.cancels.value : this.cancels,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoneyOperation(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('at: $at, ')
          ..write('userId: $userId, ')
          ..write('note: $note, ')
          ..write('cancels: $cancels')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, at, userId, note, cancels);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoneyOperation &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.at == this.at &&
          other.userId == this.userId &&
          other.note == this.note &&
          other.cancels == this.cancels);
}

class MoneyOperationsCompanion extends UpdateCompanion<MoneyOperation> {
  final Value<String> id;
  final Value<OperationKind> kind;
  final Value<int> at;
  final Value<String> userId;
  final Value<String?> note;
  final Value<String?> cancels;
  final Value<int> rowid;
  const MoneyOperationsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.at = const Value.absent(),
    this.userId = const Value.absent(),
    this.note = const Value.absent(),
    this.cancels = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MoneyOperationsCompanion.insert({
    required String id,
    required OperationKind kind,
    required int at,
    required String userId,
    this.note = const Value.absent(),
    this.cancels = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       kind = Value(kind),
       at = Value(at),
       userId = Value(userId);
  static Insertable<MoneyOperation> custom({
    Expression<String>? id,
    Expression<String>? kind,
    Expression<int>? at,
    Expression<String>? userId,
    Expression<String>? note,
    Expression<String>? cancels,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (at != null) 'at': at,
      if (userId != null) 'user_id': userId,
      if (note != null) 'note': note,
      if (cancels != null) 'cancels': cancels,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MoneyOperationsCompanion copyWith({
    Value<String>? id,
    Value<OperationKind>? kind,
    Value<int>? at,
    Value<String>? userId,
    Value<String?>? note,
    Value<String?>? cancels,
    Value<int>? rowid,
  }) {
    return MoneyOperationsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      at: at ?? this.at,
      userId: userId ?? this.userId,
      note: note ?? this.note,
      cancels: cancels ?? this.cancels,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $MoneyOperationsTable.$converterkind.toSql(kind.value),
      );
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (cancels.present) {
      map['cancels'] = Variable<String>(cancels.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoneyOperationsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('at: $at, ')
          ..write('userId: $userId, ')
          ..write('note: $note, ')
          ..write('cancels: $cancels, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MoneyEntriesTable extends MoneyEntries
    with TableInfo<$MoneyEntriesTable, MoneyEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MoneyEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES money_operations (id)',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id)',
    ),
  );
  static const VerificationMeta _customerIdMeta = const VerificationMeta(
    'customerId',
  );
  @override
  late final GeneratedColumn<String> customerId = GeneratedColumn<String>(
    'customer_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES customers (id)',
    ),
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    operationId,
    accountId,
    customerId,
    amount,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'money_entries';
  @override
  VerificationContext validateIntegrity(
    Insertable<MoneyEntry> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('customer_id')) {
      context.handle(
        _customerIdMeta,
        customerId.isAcceptableOrUnknown(data['customer_id']!, _customerIdMeta),
      );
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MoneyEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MoneyEntry(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      customerId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer_id'],
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $MoneyEntriesTable createAlias(String alias) {
    return $MoneyEntriesTable(attachedDatabase, alias);
  }
}

class MoneyEntry extends DataClass implements Insertable<MoneyEntry> {
  final int id;
  final String operationId;
  final String accountId;

  /// Who owes it, on the credit account only.
  final String? customerId;

  /// Positive when money comes into the account.
  final int amount;
  const MoneyEntry({
    required this.id,
    required this.operationId,
    required this.accountId,
    this.customerId,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['operation_id'] = Variable<String>(operationId);
    map['account_id'] = Variable<String>(accountId);
    if (!nullToAbsent || customerId != null) {
      map['customer_id'] = Variable<String>(customerId);
    }
    map['amount'] = Variable<int>(amount);
    return map;
  }

  MoneyEntriesCompanion toCompanion(bool nullToAbsent) {
    return MoneyEntriesCompanion(
      id: Value(id),
      operationId: Value(operationId),
      accountId: Value(accountId),
      customerId: customerId == null && nullToAbsent
          ? const Value.absent()
          : Value(customerId),
      amount: Value(amount),
    );
  }

  factory MoneyEntry.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MoneyEntry(
      id: serializer.fromJson<int>(json['id']),
      operationId: serializer.fromJson<String>(json['operationId']),
      accountId: serializer.fromJson<String>(json['accountId']),
      customerId: serializer.fromJson<String?>(json['customerId']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'operationId': serializer.toJson<String>(operationId),
      'accountId': serializer.toJson<String>(accountId),
      'customerId': serializer.toJson<String?>(customerId),
      'amount': serializer.toJson<int>(amount),
    };
  }

  MoneyEntry copyWith({
    int? id,
    String? operationId,
    String? accountId,
    Value<String?> customerId = const Value.absent(),
    int? amount,
  }) => MoneyEntry(
    id: id ?? this.id,
    operationId: operationId ?? this.operationId,
    accountId: accountId ?? this.accountId,
    customerId: customerId.present ? customerId.value : this.customerId,
    amount: amount ?? this.amount,
  );
  MoneyEntry copyWithCompanion(MoneyEntriesCompanion data) {
    return MoneyEntry(
      id: data.id.present ? data.id.value : this.id,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      customerId: data.customerId.present
          ? data.customerId.value
          : this.customerId,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MoneyEntry(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('accountId: $accountId, ')
          ..write('customerId: $customerId, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, operationId, accountId, customerId, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MoneyEntry &&
          other.id == this.id &&
          other.operationId == this.operationId &&
          other.accountId == this.accountId &&
          other.customerId == this.customerId &&
          other.amount == this.amount);
}

class MoneyEntriesCompanion extends UpdateCompanion<MoneyEntry> {
  final Value<int> id;
  final Value<String> operationId;
  final Value<String> accountId;
  final Value<String?> customerId;
  final Value<int> amount;
  const MoneyEntriesCompanion({
    this.id = const Value.absent(),
    this.operationId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.customerId = const Value.absent(),
    this.amount = const Value.absent(),
  });
  MoneyEntriesCompanion.insert({
    this.id = const Value.absent(),
    required String operationId,
    required String accountId,
    this.customerId = const Value.absent(),
    required int amount,
  }) : operationId = Value(operationId),
       accountId = Value(accountId),
       amount = Value(amount);
  static Insertable<MoneyEntry> custom({
    Expression<int>? id,
    Expression<String>? operationId,
    Expression<String>? accountId,
    Expression<String>? customerId,
    Expression<int>? amount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operationId != null) 'operation_id': operationId,
      if (accountId != null) 'account_id': accountId,
      if (customerId != null) 'customer_id': customerId,
      if (amount != null) 'amount': amount,
    });
  }

  MoneyEntriesCompanion copyWith({
    Value<int>? id,
    Value<String>? operationId,
    Value<String>? accountId,
    Value<String?>? customerId,
    Value<int>? amount,
  }) {
    return MoneyEntriesCompanion(
      id: id ?? this.id,
      operationId: operationId ?? this.operationId,
      accountId: accountId ?? this.accountId,
      customerId: customerId ?? this.customerId,
      amount: amount ?? this.amount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (customerId.present) {
      map['customer_id'] = Variable<String>(customerId.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MoneyEntriesCompanion(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('accountId: $accountId, ')
          ..write('customerId: $customerId, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }
}

class $DayClosingsTable extends DayClosings
    with TableInfo<$DayClosingsTable, DayClosing> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayClosingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _throughEntryMeta = const VerificationMeta(
    'throughEntry',
  );
  @override
  late final GeneratedColumn<int> throughEntry = GeneratedColumn<int>(
    'through_entry',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [id, at, userId, throughEntry];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_closings';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayClosing> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('through_entry')) {
      context.handle(
        _throughEntryMeta,
        throughEntry.isAcceptableOrUnknown(
          data['through_entry']!,
          _throughEntryMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_throughEntryMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DayClosing map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayClosing(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      throughEntry: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}through_entry'],
      )!,
    );
  }

  @override
  $DayClosingsTable createAlias(String alias) {
    return $DayClosingsTable(attachedDatabase, alias);
  }
}

class DayClosing extends DataClass implements Insertable<DayClosing> {
  final String id;
  final int at;
  final String userId;

  /// The last money entry of the day. Entries are numbered as they are written,
  /// so a wrong clock cannot move an operation to another day.
  final int throughEntry;
  const DayClosing({
    required this.id,
    required this.at,
    required this.userId,
    required this.throughEntry,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['at'] = Variable<int>(at);
    map['user_id'] = Variable<String>(userId);
    map['through_entry'] = Variable<int>(throughEntry);
    return map;
  }

  DayClosingsCompanion toCompanion(bool nullToAbsent) {
    return DayClosingsCompanion(
      id: Value(id),
      at: Value(at),
      userId: Value(userId),
      throughEntry: Value(throughEntry),
    );
  }

  factory DayClosing.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayClosing(
      id: serializer.fromJson<String>(json['id']),
      at: serializer.fromJson<int>(json['at']),
      userId: serializer.fromJson<String>(json['userId']),
      throughEntry: serializer.fromJson<int>(json['throughEntry']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'at': serializer.toJson<int>(at),
      'userId': serializer.toJson<String>(userId),
      'throughEntry': serializer.toJson<int>(throughEntry),
    };
  }

  DayClosing copyWith({
    String? id,
    int? at,
    String? userId,
    int? throughEntry,
  }) => DayClosing(
    id: id ?? this.id,
    at: at ?? this.at,
    userId: userId ?? this.userId,
    throughEntry: throughEntry ?? this.throughEntry,
  );
  DayClosing copyWithCompanion(DayClosingsCompanion data) {
    return DayClosing(
      id: data.id.present ? data.id.value : this.id,
      at: data.at.present ? data.at.value : this.at,
      userId: data.userId.present ? data.userId.value : this.userId,
      throughEntry: data.throughEntry.present
          ? data.throughEntry.value
          : this.throughEntry,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayClosing(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('userId: $userId, ')
          ..write('throughEntry: $throughEntry')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, at, userId, throughEntry);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayClosing &&
          other.id == this.id &&
          other.at == this.at &&
          other.userId == this.userId &&
          other.throughEntry == this.throughEntry);
}

class DayClosingsCompanion extends UpdateCompanion<DayClosing> {
  final Value<String> id;
  final Value<int> at;
  final Value<String> userId;
  final Value<int> throughEntry;
  final Value<int> rowid;
  const DayClosingsCompanion({
    this.id = const Value.absent(),
    this.at = const Value.absent(),
    this.userId = const Value.absent(),
    this.throughEntry = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayClosingsCompanion.insert({
    required String id,
    required int at,
    required String userId,
    required int throughEntry,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       at = Value(at),
       userId = Value(userId),
       throughEntry = Value(throughEntry);
  static Insertable<DayClosing> custom({
    Expression<String>? id,
    Expression<int>? at,
    Expression<String>? userId,
    Expression<int>? throughEntry,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (at != null) 'at': at,
      if (userId != null) 'user_id': userId,
      if (throughEntry != null) 'through_entry': throughEntry,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayClosingsCompanion copyWith({
    Value<String>? id,
    Value<int>? at,
    Value<String>? userId,
    Value<int>? throughEntry,
    Value<int>? rowid,
  }) {
    return DayClosingsCompanion(
      id: id ?? this.id,
      at: at ?? this.at,
      userId: userId ?? this.userId,
      throughEntry: throughEntry ?? this.throughEntry,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (throughEntry.present) {
      map['through_entry'] = Variable<int>(throughEntry.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayClosingsCompanion(')
          ..write('id: $id, ')
          ..write('at: $at, ')
          ..write('userId: $userId, ')
          ..write('throughEntry: $throughEntry, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DayClosingLinesTable extends DayClosingLines
    with TableInfo<$DayClosingLinesTable, DayClosingLine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DayClosingLinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _closingIdMeta = const VerificationMeta(
    'closingId',
  );
  @override
  late final GeneratedColumn<String> closingId = GeneratedColumn<String>(
    'closing_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES day_closings (id)',
    ),
  );
  static const VerificationMeta _accountIdMeta = const VerificationMeta(
    'accountId',
  );
  @override
  late final GeneratedColumn<String> accountId = GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES accounts (id)',
    ),
  );
  static const VerificationMeta _openedMeta = const VerificationMeta('opened');
  @override
  late final GeneratedColumn<int> opened = GeneratedColumn<int>(
    'opened',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moneyInMeta = const VerificationMeta(
    'moneyIn',
  );
  @override
  late final GeneratedColumn<int> moneyIn = GeneratedColumn<int>(
    'money_in',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _moneyOutMeta = const VerificationMeta(
    'moneyOut',
  );
  @override
  late final GeneratedColumn<int> moneyOut = GeneratedColumn<int>(
    'money_out',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countedMeta = const VerificationMeta(
    'counted',
  );
  @override
  late final GeneratedColumn<int> counted = GeneratedColumn<int>(
    'counted',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    closingId,
    accountId,
    opened,
    moneyIn,
    moneyOut,
    counted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'day_closing_lines';
  @override
  VerificationContext validateIntegrity(
    Insertable<DayClosingLine> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('closing_id')) {
      context.handle(
        _closingIdMeta,
        closingId.isAcceptableOrUnknown(data['closing_id']!, _closingIdMeta),
      );
    } else if (isInserting) {
      context.missing(_closingIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('opened')) {
      context.handle(
        _openedMeta,
        opened.isAcceptableOrUnknown(data['opened']!, _openedMeta),
      );
    } else if (isInserting) {
      context.missing(_openedMeta);
    }
    if (data.containsKey('money_in')) {
      context.handle(
        _moneyInMeta,
        moneyIn.isAcceptableOrUnknown(data['money_in']!, _moneyInMeta),
      );
    } else if (isInserting) {
      context.missing(_moneyInMeta);
    }
    if (data.containsKey('money_out')) {
      context.handle(
        _moneyOutMeta,
        moneyOut.isAcceptableOrUnknown(data['money_out']!, _moneyOutMeta),
      );
    } else if (isInserting) {
      context.missing(_moneyOutMeta);
    }
    if (data.containsKey('counted')) {
      context.handle(
        _countedMeta,
        counted.isAcceptableOrUnknown(data['counted']!, _countedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {closingId, accountId};
  @override
  DayClosingLine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DayClosingLine(
      closingId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}closing_id'],
      )!,
      accountId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      opened: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}opened'],
      )!,
      moneyIn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}money_in'],
      )!,
      moneyOut: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}money_out'],
      )!,
      counted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}counted'],
      ),
    );
  }

  @override
  $DayClosingLinesTable createAlias(String alias) {
    return $DayClosingLinesTable(attachedDatabase, alias);
  }
}

class DayClosingLine extends DataClass implements Insertable<DayClosingLine> {
  final String closingId;
  final String accountId;
  final int opened;
  final int moneyIn;
  final int moneyOut;

  /// What was really there; null when nobody counted it.
  final int? counted;
  const DayClosingLine({
    required this.closingId,
    required this.accountId,
    required this.opened,
    required this.moneyIn,
    required this.moneyOut,
    this.counted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['closing_id'] = Variable<String>(closingId);
    map['account_id'] = Variable<String>(accountId);
    map['opened'] = Variable<int>(opened);
    map['money_in'] = Variable<int>(moneyIn);
    map['money_out'] = Variable<int>(moneyOut);
    if (!nullToAbsent || counted != null) {
      map['counted'] = Variable<int>(counted);
    }
    return map;
  }

  DayClosingLinesCompanion toCompanion(bool nullToAbsent) {
    return DayClosingLinesCompanion(
      closingId: Value(closingId),
      accountId: Value(accountId),
      opened: Value(opened),
      moneyIn: Value(moneyIn),
      moneyOut: Value(moneyOut),
      counted: counted == null && nullToAbsent
          ? const Value.absent()
          : Value(counted),
    );
  }

  factory DayClosingLine.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DayClosingLine(
      closingId: serializer.fromJson<String>(json['closingId']),
      accountId: serializer.fromJson<String>(json['accountId']),
      opened: serializer.fromJson<int>(json['opened']),
      moneyIn: serializer.fromJson<int>(json['moneyIn']),
      moneyOut: serializer.fromJson<int>(json['moneyOut']),
      counted: serializer.fromJson<int?>(json['counted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'closingId': serializer.toJson<String>(closingId),
      'accountId': serializer.toJson<String>(accountId),
      'opened': serializer.toJson<int>(opened),
      'moneyIn': serializer.toJson<int>(moneyIn),
      'moneyOut': serializer.toJson<int>(moneyOut),
      'counted': serializer.toJson<int?>(counted),
    };
  }

  DayClosingLine copyWith({
    String? closingId,
    String? accountId,
    int? opened,
    int? moneyIn,
    int? moneyOut,
    Value<int?> counted = const Value.absent(),
  }) => DayClosingLine(
    closingId: closingId ?? this.closingId,
    accountId: accountId ?? this.accountId,
    opened: opened ?? this.opened,
    moneyIn: moneyIn ?? this.moneyIn,
    moneyOut: moneyOut ?? this.moneyOut,
    counted: counted.present ? counted.value : this.counted,
  );
  DayClosingLine copyWithCompanion(DayClosingLinesCompanion data) {
    return DayClosingLine(
      closingId: data.closingId.present ? data.closingId.value : this.closingId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      opened: data.opened.present ? data.opened.value : this.opened,
      moneyIn: data.moneyIn.present ? data.moneyIn.value : this.moneyIn,
      moneyOut: data.moneyOut.present ? data.moneyOut.value : this.moneyOut,
      counted: data.counted.present ? data.counted.value : this.counted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DayClosingLine(')
          ..write('closingId: $closingId, ')
          ..write('accountId: $accountId, ')
          ..write('opened: $opened, ')
          ..write('moneyIn: $moneyIn, ')
          ..write('moneyOut: $moneyOut, ')
          ..write('counted: $counted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(closingId, accountId, opened, moneyIn, moneyOut, counted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DayClosingLine &&
          other.closingId == this.closingId &&
          other.accountId == this.accountId &&
          other.opened == this.opened &&
          other.moneyIn == this.moneyIn &&
          other.moneyOut == this.moneyOut &&
          other.counted == this.counted);
}

class DayClosingLinesCompanion extends UpdateCompanion<DayClosingLine> {
  final Value<String> closingId;
  final Value<String> accountId;
  final Value<int> opened;
  final Value<int> moneyIn;
  final Value<int> moneyOut;
  final Value<int?> counted;
  final Value<int> rowid;
  const DayClosingLinesCompanion({
    this.closingId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.opened = const Value.absent(),
    this.moneyIn = const Value.absent(),
    this.moneyOut = const Value.absent(),
    this.counted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DayClosingLinesCompanion.insert({
    required String closingId,
    required String accountId,
    required int opened,
    required int moneyIn,
    required int moneyOut,
    this.counted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : closingId = Value(closingId),
       accountId = Value(accountId),
       opened = Value(opened),
       moneyIn = Value(moneyIn),
       moneyOut = Value(moneyOut);
  static Insertable<DayClosingLine> custom({
    Expression<String>? closingId,
    Expression<String>? accountId,
    Expression<int>? opened,
    Expression<int>? moneyIn,
    Expression<int>? moneyOut,
    Expression<int>? counted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (closingId != null) 'closing_id': closingId,
      if (accountId != null) 'account_id': accountId,
      if (opened != null) 'opened': opened,
      if (moneyIn != null) 'money_in': moneyIn,
      if (moneyOut != null) 'money_out': moneyOut,
      if (counted != null) 'counted': counted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DayClosingLinesCompanion copyWith({
    Value<String>? closingId,
    Value<String>? accountId,
    Value<int>? opened,
    Value<int>? moneyIn,
    Value<int>? moneyOut,
    Value<int?>? counted,
    Value<int>? rowid,
  }) {
    return DayClosingLinesCompanion(
      closingId: closingId ?? this.closingId,
      accountId: accountId ?? this.accountId,
      opened: opened ?? this.opened,
      moneyIn: moneyIn ?? this.moneyIn,
      moneyOut: moneyOut ?? this.moneyOut,
      counted: counted ?? this.counted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (closingId.present) {
      map['closing_id'] = Variable<String>(closingId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<String>(accountId.value);
    }
    if (opened.present) {
      map['opened'] = Variable<int>(opened.value);
    }
    if (moneyIn.present) {
      map['money_in'] = Variable<int>(moneyIn.value);
    }
    if (moneyOut.present) {
      map['money_out'] = Variable<int>(moneyOut.value);
    }
    if (counted.present) {
      map['counted'] = Variable<int>(counted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DayClosingLinesCompanion(')
          ..write('closingId: $closingId, ')
          ..write('accountId: $accountId, ')
          ..write('opened: $opened, ')
          ..write('moneyIn: $moneyIn, ')
          ..write('moneyOut: $moneyOut, ')
          ..write('counted: $counted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductsTable extends Products with TableInfo<$ProductsTable, Product> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<ProductSection, String> section =
      GeneratedColumn<String>(
        'section',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ProductSection>($ProductsTable.$convertersection);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usedMeta = const VerificationMeta('used');
  @override
  late final GeneratedColumn<bool> used = GeneratedColumn<bool>(
    'used',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("used" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activeMeta = const VerificationMeta('active');
  @override
  late final GeneratedColumn<bool> active = GeneratedColumn<bool>(
    'active',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("active" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    section,
    name,
    used,
    barcode,
    cost,
    price,
    active,
    deleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'products';
  @override
  VerificationContext validateIntegrity(
    Insertable<Product> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('used')) {
      context.handle(
        _usedMeta,
        used.isAcceptableOrUnknown(data['used']!, _usedMeta),
      );
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('active')) {
      context.handle(
        _activeMeta,
        active.isAcceptableOrUnknown(data['active']!, _activeMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Product map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Product(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      section: $ProductsTable.$convertersection.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}section'],
        )!,
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      used: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}used'],
      )!,
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost'],
      ),
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      active: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}active'],
      )!,
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
    );
  }

  @override
  $ProductsTable createAlias(String alias) {
    return $ProductsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<ProductSection, String, String> $convertersection =
      const EnumNameConverter<ProductSection>(ProductSection.values);
}

class Product extends DataClass implements Insertable<Product> {
  final String id;
  final ProductSection section;
  final String name;

  /// A used device. Each may be an item of its own, at its own price.
  final bool used;
  final String? barcode;

  /// What one was last bought at; null until it is known.
  final int? cost;
  final int price;
  final bool active;

  /// Out of every list. What was recorded with it keeps its name.
  final bool deleted;
  const Product({
    required this.id,
    required this.section,
    required this.name,
    required this.used,
    this.barcode,
    this.cost,
    required this.price,
    required this.active,
    required this.deleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    {
      map['section'] = Variable<String>(
        $ProductsTable.$convertersection.toSql(section),
      );
    }
    map['name'] = Variable<String>(name);
    map['used'] = Variable<bool>(used);
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<int>(cost);
    }
    map['price'] = Variable<int>(price);
    map['active'] = Variable<bool>(active);
    map['deleted'] = Variable<bool>(deleted);
    return map;
  }

  ProductsCompanion toCompanion(bool nullToAbsent) {
    return ProductsCompanion(
      id: Value(id),
      section: Value(section),
      name: Value(name),
      used: Value(used),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      price: Value(price),
      active: Value(active),
      deleted: Value(deleted),
    );
  }

  factory Product.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Product(
      id: serializer.fromJson<String>(json['id']),
      section: $ProductsTable.$convertersection.fromJson(
        serializer.fromJson<String>(json['section']),
      ),
      name: serializer.fromJson<String>(json['name']),
      used: serializer.fromJson<bool>(json['used']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      cost: serializer.fromJson<int?>(json['cost']),
      price: serializer.fromJson<int>(json['price']),
      active: serializer.fromJson<bool>(json['active']),
      deleted: serializer.fromJson<bool>(json['deleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'section': serializer.toJson<String>(
        $ProductsTable.$convertersection.toJson(section),
      ),
      'name': serializer.toJson<String>(name),
      'used': serializer.toJson<bool>(used),
      'barcode': serializer.toJson<String?>(barcode),
      'cost': serializer.toJson<int?>(cost),
      'price': serializer.toJson<int>(price),
      'active': serializer.toJson<bool>(active),
      'deleted': serializer.toJson<bool>(deleted),
    };
  }

  Product copyWith({
    String? id,
    ProductSection? section,
    String? name,
    bool? used,
    Value<String?> barcode = const Value.absent(),
    Value<int?> cost = const Value.absent(),
    int? price,
    bool? active,
    bool? deleted,
  }) => Product(
    id: id ?? this.id,
    section: section ?? this.section,
    name: name ?? this.name,
    used: used ?? this.used,
    barcode: barcode.present ? barcode.value : this.barcode,
    cost: cost.present ? cost.value : this.cost,
    price: price ?? this.price,
    active: active ?? this.active,
    deleted: deleted ?? this.deleted,
  );
  Product copyWithCompanion(ProductsCompanion data) {
    return Product(
      id: data.id.present ? data.id.value : this.id,
      section: data.section.present ? data.section.value : this.section,
      name: data.name.present ? data.name.value : this.name,
      used: data.used.present ? data.used.value : this.used,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      cost: data.cost.present ? data.cost.value : this.cost,
      price: data.price.present ? data.price.value : this.price,
      active: data.active.present ? data.active.value : this.active,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Product(')
          ..write('id: $id, ')
          ..write('section: $section, ')
          ..write('name: $name, ')
          ..write('used: $used, ')
          ..write('barcode: $barcode, ')
          ..write('cost: $cost, ')
          ..write('price: $price, ')
          ..write('active: $active, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    section,
    name,
    used,
    barcode,
    cost,
    price,
    active,
    deleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Product &&
          other.id == this.id &&
          other.section == this.section &&
          other.name == this.name &&
          other.used == this.used &&
          other.barcode == this.barcode &&
          other.cost == this.cost &&
          other.price == this.price &&
          other.active == this.active &&
          other.deleted == this.deleted);
}

class ProductsCompanion extends UpdateCompanion<Product> {
  final Value<String> id;
  final Value<ProductSection> section;
  final Value<String> name;
  final Value<bool> used;
  final Value<String?> barcode;
  final Value<int?> cost;
  final Value<int> price;
  final Value<bool> active;
  final Value<bool> deleted;
  final Value<int> rowid;
  const ProductsCompanion({
    this.id = const Value.absent(),
    this.section = const Value.absent(),
    this.name = const Value.absent(),
    this.used = const Value.absent(),
    this.barcode = const Value.absent(),
    this.cost = const Value.absent(),
    this.price = const Value.absent(),
    this.active = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductsCompanion.insert({
    required String id,
    required ProductSection section,
    required String name,
    this.used = const Value.absent(),
    this.barcode = const Value.absent(),
    this.cost = const Value.absent(),
    required int price,
    this.active = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       section = Value(section),
       name = Value(name),
       price = Value(price);
  static Insertable<Product> custom({
    Expression<String>? id,
    Expression<String>? section,
    Expression<String>? name,
    Expression<bool>? used,
    Expression<String>? barcode,
    Expression<int>? cost,
    Expression<int>? price,
    Expression<bool>? active,
    Expression<bool>? deleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (section != null) 'section': section,
      if (name != null) 'name': name,
      if (used != null) 'used': used,
      if (barcode != null) 'barcode': barcode,
      if (cost != null) 'cost': cost,
      if (price != null) 'price': price,
      if (active != null) 'active': active,
      if (deleted != null) 'deleted': deleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductsCompanion copyWith({
    Value<String>? id,
    Value<ProductSection>? section,
    Value<String>? name,
    Value<bool>? used,
    Value<String?>? barcode,
    Value<int?>? cost,
    Value<int>? price,
    Value<bool>? active,
    Value<bool>? deleted,
    Value<int>? rowid,
  }) {
    return ProductsCompanion(
      id: id ?? this.id,
      section: section ?? this.section,
      name: name ?? this.name,
      used: used ?? this.used,
      barcode: barcode ?? this.barcode,
      cost: cost ?? this.cost,
      price: price ?? this.price,
      active: active ?? this.active,
      deleted: deleted ?? this.deleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (section.present) {
      map['section'] = Variable<String>(
        $ProductsTable.$convertersection.toSql(section.value),
      );
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (used.present) {
      map['used'] = Variable<bool>(used.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (active.present) {
      map['active'] = Variable<bool>(active.value);
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductsCompanion(')
          ..write('id: $id, ')
          ..write('section: $section, ')
          ..write('name: $name, ')
          ..write('used: $used, ')
          ..write('barcode: $barcode, ')
          ..write('cost: $cost, ')
          ..write('price: $price, ')
          ..write('active: $active, ')
          ..write('deleted: $deleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ProductPiecesTable extends ProductPieces
    with TableInfo<$ProductPiecesTable, ProductPiece> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProductPiecesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _serialMeta = const VerificationMeta('serial');
  @override
  late final GeneratedColumn<String> serial = GeneratedColumn<String>(
    'serial',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
    'cost',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, productId, serial, cost];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'product_pieces';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProductPiece> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('serial')) {
      context.handle(
        _serialMeta,
        serial.isAcceptableOrUnknown(data['serial']!, _serialMeta),
      );
    } else if (isInserting) {
      context.missing(_serialMeta);
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    } else if (isInserting) {
      context.missing(_costMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ProductPiece map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProductPiece(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      serial: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serial'],
      )!,
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost'],
      )!,
    );
  }

  @override
  $ProductPiecesTable createAlias(String alias) {
    return $ProductPiecesTable(attachedDatabase, alias);
  }
}

class ProductPiece extends DataClass implements Insertable<ProductPiece> {
  final String id;
  final String productId;

  /// Not unique: a phone that was sold may be bought back. No two in stock
  /// share one.
  final String serial;
  final int cost;
  const ProductPiece({
    required this.id,
    required this.productId,
    required this.serial,
    required this.cost,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['product_id'] = Variable<String>(productId);
    map['serial'] = Variable<String>(serial);
    map['cost'] = Variable<int>(cost);
    return map;
  }

  ProductPiecesCompanion toCompanion(bool nullToAbsent) {
    return ProductPiecesCompanion(
      id: Value(id),
      productId: Value(productId),
      serial: Value(serial),
      cost: Value(cost),
    );
  }

  factory ProductPiece.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProductPiece(
      id: serializer.fromJson<String>(json['id']),
      productId: serializer.fromJson<String>(json['productId']),
      serial: serializer.fromJson<String>(json['serial']),
      cost: serializer.fromJson<int>(json['cost']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'productId': serializer.toJson<String>(productId),
      'serial': serializer.toJson<String>(serial),
      'cost': serializer.toJson<int>(cost),
    };
  }

  ProductPiece copyWith({
    String? id,
    String? productId,
    String? serial,
    int? cost,
  }) => ProductPiece(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    serial: serial ?? this.serial,
    cost: cost ?? this.cost,
  );
  ProductPiece copyWithCompanion(ProductPiecesCompanion data) {
    return ProductPiece(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      serial: data.serial.present ? data.serial.value : this.serial,
      cost: data.cost.present ? data.cost.value : this.cost,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProductPiece(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('serial: $serial, ')
          ..write('cost: $cost')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, productId, serial, cost);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProductPiece &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.serial == this.serial &&
          other.cost == this.cost);
}

class ProductPiecesCompanion extends UpdateCompanion<ProductPiece> {
  final Value<String> id;
  final Value<String> productId;
  final Value<String> serial;
  final Value<int> cost;
  final Value<int> rowid;
  const ProductPiecesCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.serial = const Value.absent(),
    this.cost = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProductPiecesCompanion.insert({
    required String id,
    required String productId,
    required String serial,
    required int cost,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       productId = Value(productId),
       serial = Value(serial),
       cost = Value(cost);
  static Insertable<ProductPiece> custom({
    Expression<String>? id,
    Expression<String>? productId,
    Expression<String>? serial,
    Expression<int>? cost,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (serial != null) 'serial': serial,
      if (cost != null) 'cost': cost,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProductPiecesCompanion copyWith({
    Value<String>? id,
    Value<String>? productId,
    Value<String>? serial,
    Value<int>? cost,
    Value<int>? rowid,
  }) {
    return ProductPiecesCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      serial: serial ?? this.serial,
      cost: cost ?? this.cost,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (serial.present) {
      map['serial'] = Variable<String>(serial.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProductPiecesCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('serial: $serial, ')
          ..write('cost: $cost, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $StockMovementsTable extends StockMovements
    with TableInfo<$StockMovementsTable, StockMovement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StockMovementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES product_pieces (id)',
    ),
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StockReason, String> reason =
      GeneratedColumn<String>(
        'reason',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<StockReason>($StockMovementsTable.$converterreason);
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES money_operations (id)',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _costBeforeMeta = const VerificationMeta(
    'costBefore',
  );
  @override
  late final GeneratedColumn<int> costBefore = GeneratedColumn<int>(
    'cost_before',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    productId,
    pieceId,
    quantity,
    reason,
    operationId,
    at,
    userId,
    note,
    cost,
    costBefore,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stock_movements';
  @override
  VerificationContext validateIntegrity(
    Insertable<StockMovement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('cost_before')) {
      context.handle(
        _costBeforeMeta,
        costBefore.isAcceptableOrUnknown(data['cost_before']!, _costBeforeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  StockMovement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StockMovement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      ),
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      reason: $StockMovementsTable.$converterreason.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}reason'],
        )!,
      ),
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost'],
      ),
      costBefore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost_before'],
      ),
    );
  }

  @override
  $StockMovementsTable createAlias(String alias) {
    return $StockMovementsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<StockReason, String, String> $converterreason =
      const EnumNameConverter<StockReason>(StockReason.values);
}

class StockMovement extends DataClass implements Insertable<StockMovement> {
  final int id;
  final String productId;
  final String? pieceId;

  /// Positive when goods come in.
  final int quantity;
  final StockReason reason;

  /// The money that moved with it, if any did.
  final String? operationId;
  final int at;
  final String userId;
  final String? note;

  /// What one was bought at when goods came in, and what the item cost before
  /// that, for taking a mistake back.
  final int? cost;
  final int? costBefore;
  const StockMovement({
    required this.id,
    required this.productId,
    this.pieceId,
    required this.quantity,
    required this.reason,
    this.operationId,
    required this.at,
    required this.userId,
    this.note,
    this.cost,
    this.costBefore,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['product_id'] = Variable<String>(productId);
    if (!nullToAbsent || pieceId != null) {
      map['piece_id'] = Variable<String>(pieceId);
    }
    map['quantity'] = Variable<int>(quantity);
    {
      map['reason'] = Variable<String>(
        $StockMovementsTable.$converterreason.toSql(reason),
      );
    }
    if (!nullToAbsent || operationId != null) {
      map['operation_id'] = Variable<String>(operationId);
    }
    map['at'] = Variable<int>(at);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<int>(cost);
    }
    if (!nullToAbsent || costBefore != null) {
      map['cost_before'] = Variable<int>(costBefore);
    }
    return map;
  }

  StockMovementsCompanion toCompanion(bool nullToAbsent) {
    return StockMovementsCompanion(
      id: Value(id),
      productId: Value(productId),
      pieceId: pieceId == null && nullToAbsent
          ? const Value.absent()
          : Value(pieceId),
      quantity: Value(quantity),
      reason: Value(reason),
      operationId: operationId == null && nullToAbsent
          ? const Value.absent()
          : Value(operationId),
      at: Value(at),
      userId: Value(userId),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      costBefore: costBefore == null && nullToAbsent
          ? const Value.absent()
          : Value(costBefore),
    );
  }

  factory StockMovement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StockMovement(
      id: serializer.fromJson<int>(json['id']),
      productId: serializer.fromJson<String>(json['productId']),
      pieceId: serializer.fromJson<String?>(json['pieceId']),
      quantity: serializer.fromJson<int>(json['quantity']),
      reason: $StockMovementsTable.$converterreason.fromJson(
        serializer.fromJson<String>(json['reason']),
      ),
      operationId: serializer.fromJson<String?>(json['operationId']),
      at: serializer.fromJson<int>(json['at']),
      userId: serializer.fromJson<String>(json['userId']),
      note: serializer.fromJson<String?>(json['note']),
      cost: serializer.fromJson<int?>(json['cost']),
      costBefore: serializer.fromJson<int?>(json['costBefore']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'productId': serializer.toJson<String>(productId),
      'pieceId': serializer.toJson<String?>(pieceId),
      'quantity': serializer.toJson<int>(quantity),
      'reason': serializer.toJson<String>(
        $StockMovementsTable.$converterreason.toJson(reason),
      ),
      'operationId': serializer.toJson<String?>(operationId),
      'at': serializer.toJson<int>(at),
      'userId': serializer.toJson<String>(userId),
      'note': serializer.toJson<String?>(note),
      'cost': serializer.toJson<int?>(cost),
      'costBefore': serializer.toJson<int?>(costBefore),
    };
  }

  StockMovement copyWith({
    int? id,
    String? productId,
    Value<String?> pieceId = const Value.absent(),
    int? quantity,
    StockReason? reason,
    Value<String?> operationId = const Value.absent(),
    int? at,
    String? userId,
    Value<String?> note = const Value.absent(),
    Value<int?> cost = const Value.absent(),
    Value<int?> costBefore = const Value.absent(),
  }) => StockMovement(
    id: id ?? this.id,
    productId: productId ?? this.productId,
    pieceId: pieceId.present ? pieceId.value : this.pieceId,
    quantity: quantity ?? this.quantity,
    reason: reason ?? this.reason,
    operationId: operationId.present ? operationId.value : this.operationId,
    at: at ?? this.at,
    userId: userId ?? this.userId,
    note: note.present ? note.value : this.note,
    cost: cost.present ? cost.value : this.cost,
    costBefore: costBefore.present ? costBefore.value : this.costBefore,
  );
  StockMovement copyWithCompanion(StockMovementsCompanion data) {
    return StockMovement(
      id: data.id.present ? data.id.value : this.id,
      productId: data.productId.present ? data.productId.value : this.productId,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      reason: data.reason.present ? data.reason.value : this.reason,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      at: data.at.present ? data.at.value : this.at,
      userId: data.userId.present ? data.userId.value : this.userId,
      note: data.note.present ? data.note.value : this.note,
      cost: data.cost.present ? data.cost.value : this.cost,
      costBefore: data.costBefore.present
          ? data.costBefore.value
          : this.costBefore,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StockMovement(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('pieceId: $pieceId, ')
          ..write('quantity: $quantity, ')
          ..write('reason: $reason, ')
          ..write('operationId: $operationId, ')
          ..write('at: $at, ')
          ..write('userId: $userId, ')
          ..write('note: $note, ')
          ..write('cost: $cost, ')
          ..write('costBefore: $costBefore')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    productId,
    pieceId,
    quantity,
    reason,
    operationId,
    at,
    userId,
    note,
    cost,
    costBefore,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StockMovement &&
          other.id == this.id &&
          other.productId == this.productId &&
          other.pieceId == this.pieceId &&
          other.quantity == this.quantity &&
          other.reason == this.reason &&
          other.operationId == this.operationId &&
          other.at == this.at &&
          other.userId == this.userId &&
          other.note == this.note &&
          other.cost == this.cost &&
          other.costBefore == this.costBefore);
}

class StockMovementsCompanion extends UpdateCompanion<StockMovement> {
  final Value<int> id;
  final Value<String> productId;
  final Value<String?> pieceId;
  final Value<int> quantity;
  final Value<StockReason> reason;
  final Value<String?> operationId;
  final Value<int> at;
  final Value<String> userId;
  final Value<String?> note;
  final Value<int?> cost;
  final Value<int?> costBefore;
  const StockMovementsCompanion({
    this.id = const Value.absent(),
    this.productId = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.quantity = const Value.absent(),
    this.reason = const Value.absent(),
    this.operationId = const Value.absent(),
    this.at = const Value.absent(),
    this.userId = const Value.absent(),
    this.note = const Value.absent(),
    this.cost = const Value.absent(),
    this.costBefore = const Value.absent(),
  });
  StockMovementsCompanion.insert({
    this.id = const Value.absent(),
    required String productId,
    this.pieceId = const Value.absent(),
    required int quantity,
    required StockReason reason,
    this.operationId = const Value.absent(),
    required int at,
    required String userId,
    this.note = const Value.absent(),
    this.cost = const Value.absent(),
    this.costBefore = const Value.absent(),
  }) : productId = Value(productId),
       quantity = Value(quantity),
       reason = Value(reason),
       at = Value(at),
       userId = Value(userId);
  static Insertable<StockMovement> custom({
    Expression<int>? id,
    Expression<String>? productId,
    Expression<String>? pieceId,
    Expression<int>? quantity,
    Expression<String>? reason,
    Expression<String>? operationId,
    Expression<int>? at,
    Expression<String>? userId,
    Expression<String>? note,
    Expression<int>? cost,
    Expression<int>? costBefore,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (productId != null) 'product_id': productId,
      if (pieceId != null) 'piece_id': pieceId,
      if (quantity != null) 'quantity': quantity,
      if (reason != null) 'reason': reason,
      if (operationId != null) 'operation_id': operationId,
      if (at != null) 'at': at,
      if (userId != null) 'user_id': userId,
      if (note != null) 'note': note,
      if (cost != null) 'cost': cost,
      if (costBefore != null) 'cost_before': costBefore,
    });
  }

  StockMovementsCompanion copyWith({
    Value<int>? id,
    Value<String>? productId,
    Value<String?>? pieceId,
    Value<int>? quantity,
    Value<StockReason>? reason,
    Value<String?>? operationId,
    Value<int>? at,
    Value<String>? userId,
    Value<String?>? note,
    Value<int?>? cost,
    Value<int?>? costBefore,
  }) {
    return StockMovementsCompanion(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      pieceId: pieceId ?? this.pieceId,
      quantity: quantity ?? this.quantity,
      reason: reason ?? this.reason,
      operationId: operationId ?? this.operationId,
      at: at ?? this.at,
      userId: userId ?? this.userId,
      note: note ?? this.note,
      cost: cost ?? this.cost,
      costBefore: costBefore ?? this.costBefore,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(
        $StockMovementsTable.$converterreason.toSql(reason.value),
      );
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    if (costBefore.present) {
      map['cost_before'] = Variable<int>(costBefore.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StockMovementsCompanion(')
          ..write('id: $id, ')
          ..write('productId: $productId, ')
          ..write('pieceId: $pieceId, ')
          ..write('quantity: $quantity, ')
          ..write('reason: $reason, ')
          ..write('operationId: $operationId, ')
          ..write('at: $at, ')
          ..write('userId: $userId, ')
          ..write('note: $note, ')
          ..write('cost: $cost, ')
          ..write('costBefore: $costBefore')
          ..write(')'))
        .toString();
  }
}

class $SalesTable extends Sales with TableInfo<$SalesTable, SaleRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SalesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES money_operations (id)',
    ),
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _returnsMeta = const VerificationMeta(
    'returns',
  );
  @override
  late final GeneratedColumn<String> returns = GeneratedColumn<String>(
    'returns',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sales (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [id, number, returns];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sales';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    }
    if (data.containsKey('returns')) {
      context.handle(
        _returnsMeta,
        returns.isAcceptableOrUnknown(data['returns']!, _returnsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SaleRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      ),
      returns: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}returns'],
      ),
    );
  }

  @override
  $SalesTable createAlias(String alias) {
    return $SalesTable(attachedDatabase, alias);
  }
}

class SaleRow extends DataClass implements Insertable<SaleRow> {
  final String id;

  /// The invoice's number, from 1. A return has none.
  final int? number;
  final String? returns;
  const SaleRow({required this.id, this.number, this.returns});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || number != null) {
      map['number'] = Variable<int>(number);
    }
    if (!nullToAbsent || returns != null) {
      map['returns'] = Variable<String>(returns);
    }
    return map;
  }

  SalesCompanion toCompanion(bool nullToAbsent) {
    return SalesCompanion(
      id: Value(id),
      number: number == null && nullToAbsent
          ? const Value.absent()
          : Value(number),
      returns: returns == null && nullToAbsent
          ? const Value.absent()
          : Value(returns),
    );
  }

  factory SaleRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleRow(
      id: serializer.fromJson<String>(json['id']),
      number: serializer.fromJson<int?>(json['number']),
      returns: serializer.fromJson<String?>(json['returns']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'number': serializer.toJson<int?>(number),
      'returns': serializer.toJson<String?>(returns),
    };
  }

  SaleRow copyWith({
    String? id,
    Value<int?> number = const Value.absent(),
    Value<String?> returns = const Value.absent(),
  }) => SaleRow(
    id: id ?? this.id,
    number: number.present ? number.value : this.number,
    returns: returns.present ? returns.value : this.returns,
  );
  SaleRow copyWithCompanion(SalesCompanion data) {
    return SaleRow(
      id: data.id.present ? data.id.value : this.id,
      number: data.number.present ? data.number.value : this.number,
      returns: data.returns.present ? data.returns.value : this.returns,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleRow(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('returns: $returns')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, number, returns);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleRow &&
          other.id == this.id &&
          other.number == this.number &&
          other.returns == this.returns);
}

class SalesCompanion extends UpdateCompanion<SaleRow> {
  final Value<String> id;
  final Value<int?> number;
  final Value<String?> returns;
  final Value<int> rowid;
  const SalesCompanion({
    this.id = const Value.absent(),
    this.number = const Value.absent(),
    this.returns = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SalesCompanion.insert({
    required String id,
    this.number = const Value.absent(),
    this.returns = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<SaleRow> custom({
    Expression<String>? id,
    Expression<int>? number,
    Expression<String>? returns,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (number != null) 'number': number,
      if (returns != null) 'returns': returns,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SalesCompanion copyWith({
    Value<String>? id,
    Value<int?>? number,
    Value<String?>? returns,
    Value<int>? rowid,
  }) {
    return SalesCompanion(
      id: id ?? this.id,
      number: number ?? this.number,
      returns: returns ?? this.returns,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (returns.present) {
      map['returns'] = Variable<String>(returns.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SalesCompanion(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('returns: $returns, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SaleItemsTable extends SaleItems
    with TableInfo<$SaleItemsTable, SaleItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SaleItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _saleIdMeta = const VerificationMeta('saleId');
  @override
  late final GeneratedColumn<String> saleId = GeneratedColumn<String>(
    'sale_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sales (id)',
    ),
  );
  static const VerificationMeta _productIdMeta = const VerificationMeta(
    'productId',
  );
  @override
  late final GeneratedColumn<String> productId = GeneratedColumn<String>(
    'product_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES products (id)',
    ),
  );
  static const VerificationMeta _pieceIdMeta = const VerificationMeta(
    'pieceId',
  );
  @override
  late final GeneratedColumn<String> pieceId = GeneratedColumn<String>(
    'piece_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES product_pieces (id)',
    ),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<int> quantity = GeneratedColumn<int>(
    'quantity',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priceMeta = const VerificationMeta('price');
  @override
  late final GeneratedColumn<int> price = GeneratedColumn<int>(
    'price',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _returnsItemMeta = const VerificationMeta(
    'returnsItem',
  );
  @override
  late final GeneratedColumn<int> returnsItem = GeneratedColumn<int>(
    'returns_item',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sale_items (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    saleId,
    productId,
    pieceId,
    name,
    quantity,
    price,
    cost,
    returnsItem,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sale_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SaleItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('sale_id')) {
      context.handle(
        _saleIdMeta,
        saleId.isAcceptableOrUnknown(data['sale_id']!, _saleIdMeta),
      );
    } else if (isInserting) {
      context.missing(_saleIdMeta);
    }
    if (data.containsKey('product_id')) {
      context.handle(
        _productIdMeta,
        productId.isAcceptableOrUnknown(data['product_id']!, _productIdMeta),
      );
    } else if (isInserting) {
      context.missing(_productIdMeta);
    }
    if (data.containsKey('piece_id')) {
      context.handle(
        _pieceIdMeta,
        pieceId.isAcceptableOrUnknown(data['piece_id']!, _pieceIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('price')) {
      context.handle(
        _priceMeta,
        price.isAcceptableOrUnknown(data['price']!, _priceMeta),
      );
    } else if (isInserting) {
      context.missing(_priceMeta);
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('returns_item')) {
      context.handle(
        _returnsItemMeta,
        returnsItem.isAcceptableOrUnknown(
          data['returns_item']!,
          _returnsItemMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SaleItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SaleItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      saleId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sale_id'],
      )!,
      productId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}product_id'],
      )!,
      pieceId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}piece_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}quantity'],
      )!,
      price: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price'],
      )!,
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost'],
      ),
      returnsItem: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}returns_item'],
      ),
    );
  }

  @override
  $SaleItemsTable createAlias(String alias) {
    return $SaleItemsTable(attachedDatabase, alias);
  }
}

class SaleItem extends DataClass implements Insertable<SaleItem> {
  final int id;
  final String saleId;
  final String productId;
  final String? pieceId;
  final String name;

  /// Below zero in a return.
  final int quantity;

  /// Of each one. The cost is null when it was not known.
  final int price;
  final int? cost;

  /// In a return, the item it takes from.
  final int? returnsItem;
  const SaleItem({
    required this.id,
    required this.saleId,
    required this.productId,
    this.pieceId,
    required this.name,
    required this.quantity,
    required this.price,
    this.cost,
    this.returnsItem,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['sale_id'] = Variable<String>(saleId);
    map['product_id'] = Variable<String>(productId);
    if (!nullToAbsent || pieceId != null) {
      map['piece_id'] = Variable<String>(pieceId);
    }
    map['name'] = Variable<String>(name);
    map['quantity'] = Variable<int>(quantity);
    map['price'] = Variable<int>(price);
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<int>(cost);
    }
    if (!nullToAbsent || returnsItem != null) {
      map['returns_item'] = Variable<int>(returnsItem);
    }
    return map;
  }

  SaleItemsCompanion toCompanion(bool nullToAbsent) {
    return SaleItemsCompanion(
      id: Value(id),
      saleId: Value(saleId),
      productId: Value(productId),
      pieceId: pieceId == null && nullToAbsent
          ? const Value.absent()
          : Value(pieceId),
      name: Value(name),
      quantity: Value(quantity),
      price: Value(price),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      returnsItem: returnsItem == null && nullToAbsent
          ? const Value.absent()
          : Value(returnsItem),
    );
  }

  factory SaleItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SaleItem(
      id: serializer.fromJson<int>(json['id']),
      saleId: serializer.fromJson<String>(json['saleId']),
      productId: serializer.fromJson<String>(json['productId']),
      pieceId: serializer.fromJson<String?>(json['pieceId']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<int>(json['quantity']),
      price: serializer.fromJson<int>(json['price']),
      cost: serializer.fromJson<int?>(json['cost']),
      returnsItem: serializer.fromJson<int?>(json['returnsItem']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'saleId': serializer.toJson<String>(saleId),
      'productId': serializer.toJson<String>(productId),
      'pieceId': serializer.toJson<String?>(pieceId),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<int>(quantity),
      'price': serializer.toJson<int>(price),
      'cost': serializer.toJson<int?>(cost),
      'returnsItem': serializer.toJson<int?>(returnsItem),
    };
  }

  SaleItem copyWith({
    int? id,
    String? saleId,
    String? productId,
    Value<String?> pieceId = const Value.absent(),
    String? name,
    int? quantity,
    int? price,
    Value<int?> cost = const Value.absent(),
    Value<int?> returnsItem = const Value.absent(),
  }) => SaleItem(
    id: id ?? this.id,
    saleId: saleId ?? this.saleId,
    productId: productId ?? this.productId,
    pieceId: pieceId.present ? pieceId.value : this.pieceId,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    price: price ?? this.price,
    cost: cost.present ? cost.value : this.cost,
    returnsItem: returnsItem.present ? returnsItem.value : this.returnsItem,
  );
  SaleItem copyWithCompanion(SaleItemsCompanion data) {
    return SaleItem(
      id: data.id.present ? data.id.value : this.id,
      saleId: data.saleId.present ? data.saleId.value : this.saleId,
      productId: data.productId.present ? data.productId.value : this.productId,
      pieceId: data.pieceId.present ? data.pieceId.value : this.pieceId,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      price: data.price.present ? data.price.value : this.price,
      cost: data.cost.present ? data.cost.value : this.cost,
      returnsItem: data.returnsItem.present
          ? data.returnsItem.value
          : this.returnsItem,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SaleItem(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('productId: $productId, ')
          ..write('pieceId: $pieceId, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('price: $price, ')
          ..write('cost: $cost, ')
          ..write('returnsItem: $returnsItem')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    saleId,
    productId,
    pieceId,
    name,
    quantity,
    price,
    cost,
    returnsItem,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SaleItem &&
          other.id == this.id &&
          other.saleId == this.saleId &&
          other.productId == this.productId &&
          other.pieceId == this.pieceId &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.price == this.price &&
          other.cost == this.cost &&
          other.returnsItem == this.returnsItem);
}

class SaleItemsCompanion extends UpdateCompanion<SaleItem> {
  final Value<int> id;
  final Value<String> saleId;
  final Value<String> productId;
  final Value<String?> pieceId;
  final Value<String> name;
  final Value<int> quantity;
  final Value<int> price;
  final Value<int?> cost;
  final Value<int?> returnsItem;
  const SaleItemsCompanion({
    this.id = const Value.absent(),
    this.saleId = const Value.absent(),
    this.productId = const Value.absent(),
    this.pieceId = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.price = const Value.absent(),
    this.cost = const Value.absent(),
    this.returnsItem = const Value.absent(),
  });
  SaleItemsCompanion.insert({
    this.id = const Value.absent(),
    required String saleId,
    required String productId,
    this.pieceId = const Value.absent(),
    required String name,
    required int quantity,
    required int price,
    this.cost = const Value.absent(),
    this.returnsItem = const Value.absent(),
  }) : saleId = Value(saleId),
       productId = Value(productId),
       name = Value(name),
       quantity = Value(quantity),
       price = Value(price);
  static Insertable<SaleItem> custom({
    Expression<int>? id,
    Expression<String>? saleId,
    Expression<String>? productId,
    Expression<String>? pieceId,
    Expression<String>? name,
    Expression<int>? quantity,
    Expression<int>? price,
    Expression<int>? cost,
    Expression<int>? returnsItem,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (saleId != null) 'sale_id': saleId,
      if (productId != null) 'product_id': productId,
      if (pieceId != null) 'piece_id': pieceId,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (price != null) 'price': price,
      if (cost != null) 'cost': cost,
      if (returnsItem != null) 'returns_item': returnsItem,
    });
  }

  SaleItemsCompanion copyWith({
    Value<int>? id,
    Value<String>? saleId,
    Value<String>? productId,
    Value<String?>? pieceId,
    Value<String>? name,
    Value<int>? quantity,
    Value<int>? price,
    Value<int?>? cost,
    Value<int?>? returnsItem,
  }) {
    return SaleItemsCompanion(
      id: id ?? this.id,
      saleId: saleId ?? this.saleId,
      productId: productId ?? this.productId,
      pieceId: pieceId ?? this.pieceId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      cost: cost ?? this.cost,
      returnsItem: returnsItem ?? this.returnsItem,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (saleId.present) {
      map['sale_id'] = Variable<String>(saleId.value);
    }
    if (productId.present) {
      map['product_id'] = Variable<String>(productId.value);
    }
    if (pieceId.present) {
      map['piece_id'] = Variable<String>(pieceId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<int>(quantity.value);
    }
    if (price.present) {
      map['price'] = Variable<int>(price.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    if (returnsItem.present) {
      map['returns_item'] = Variable<int>(returnsItem.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SaleItemsCompanion(')
          ..write('id: $id, ')
          ..write('saleId: $saleId, ')
          ..write('productId: $productId, ')
          ..write('pieceId: $pieceId, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('price: $price, ')
          ..write('cost: $cost, ')
          ..write('returnsItem: $returnsItem')
          ..write(')'))
        .toString();
  }
}

class $RepairsTable extends Repairs with TableInfo<$RepairsTable, RepairRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepairsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _numberMeta = const VerificationMeta('number');
  @override
  late final GeneratedColumn<int> number = GeneratedColumn<int>(
    'number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _customerMeta = const VerificationMeta(
    'customer',
  );
  @override
  late final GeneratedColumn<String> customer = GeneratedColumn<String>(
    'customer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
    'phone',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _deviceMeta = const VerificationMeta('device');
  @override
  late final GeneratedColumn<String> device = GeneratedColumn<String>(
    'device',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _faultMeta = const VerificationMeta('fault');
  @override
  late final GeneratedColumn<String> fault = GeneratedColumn<String>(
    'fault',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<RepairStatus, String> status =
      GeneratedColumn<String>(
        'status',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RepairStatus>($RepairsTable.$converterstatus);
  static const VerificationMeta _deletedMeta = const VerificationMeta(
    'deleted',
  );
  @override
  late final GeneratedColumn<bool> deleted = GeneratedColumn<bool>(
    'deleted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("deleted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    number,
    customer,
    phone,
    device,
    fault,
    cost,
    status,
    deleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repairs';
  @override
  VerificationContext validateIntegrity(
    Insertable<RepairRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('number')) {
      context.handle(
        _numberMeta,
        number.isAcceptableOrUnknown(data['number']!, _numberMeta),
      );
    } else if (isInserting) {
      context.missing(_numberMeta);
    }
    if (data.containsKey('customer')) {
      context.handle(
        _customerMeta,
        customer.isAcceptableOrUnknown(data['customer']!, _customerMeta),
      );
    } else if (isInserting) {
      context.missing(_customerMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
        _phoneMeta,
        phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta),
      );
    }
    if (data.containsKey('device')) {
      context.handle(
        _deviceMeta,
        device.isAcceptableOrUnknown(data['device']!, _deviceMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceMeta);
    }
    if (data.containsKey('fault')) {
      context.handle(
        _faultMeta,
        fault.isAcceptableOrUnknown(data['fault']!, _faultMeta),
      );
    } else if (isInserting) {
      context.missing(_faultMeta);
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    if (data.containsKey('deleted')) {
      context.handle(
        _deletedMeta,
        deleted.isAcceptableOrUnknown(data['deleted']!, _deletedMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RepairRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RepairRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      number: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}number'],
      )!,
      customer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}customer'],
      )!,
      phone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone'],
      ),
      device: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device'],
      )!,
      fault: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fault'],
      )!,
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost'],
      ),
      status: $RepairsTable.$converterstatus.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}status'],
        )!,
      ),
      deleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}deleted'],
      )!,
    );
  }

  @override
  $RepairsTable createAlias(String alias) {
    return $RepairsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RepairStatus, String, String> $converterstatus =
      const EnumNameConverter<RepairStatus>(RepairStatus.values);
}

class RepairRow extends DataClass implements Insertable<RepairRow> {
  final String id;

  /// From 1. The barcode on the sticker is made from it.
  final int number;
  final String customer;
  final String? phone;
  final String device;
  final String fault;

  /// What was agreed on; null until it is.
  final int? cost;
  final RepairStatus status;

  /// Out of every list. What was recorded with it keeps its name.
  final bool deleted;
  const RepairRow({
    required this.id,
    required this.number,
    required this.customer,
    this.phone,
    required this.device,
    required this.fault,
    this.cost,
    required this.status,
    required this.deleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['number'] = Variable<int>(number);
    map['customer'] = Variable<String>(customer);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    map['device'] = Variable<String>(device);
    map['fault'] = Variable<String>(fault);
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<int>(cost);
    }
    {
      map['status'] = Variable<String>(
        $RepairsTable.$converterstatus.toSql(status),
      );
    }
    map['deleted'] = Variable<bool>(deleted);
    return map;
  }

  RepairsCompanion toCompanion(bool nullToAbsent) {
    return RepairsCompanion(
      id: Value(id),
      number: Value(number),
      customer: Value(customer),
      phone: phone == null && nullToAbsent
          ? const Value.absent()
          : Value(phone),
      device: Value(device),
      fault: Value(fault),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
      status: Value(status),
      deleted: Value(deleted),
    );
  }

  factory RepairRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RepairRow(
      id: serializer.fromJson<String>(json['id']),
      number: serializer.fromJson<int>(json['number']),
      customer: serializer.fromJson<String>(json['customer']),
      phone: serializer.fromJson<String?>(json['phone']),
      device: serializer.fromJson<String>(json['device']),
      fault: serializer.fromJson<String>(json['fault']),
      cost: serializer.fromJson<int?>(json['cost']),
      status: $RepairsTable.$converterstatus.fromJson(
        serializer.fromJson<String>(json['status']),
      ),
      deleted: serializer.fromJson<bool>(json['deleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'number': serializer.toJson<int>(number),
      'customer': serializer.toJson<String>(customer),
      'phone': serializer.toJson<String?>(phone),
      'device': serializer.toJson<String>(device),
      'fault': serializer.toJson<String>(fault),
      'cost': serializer.toJson<int?>(cost),
      'status': serializer.toJson<String>(
        $RepairsTable.$converterstatus.toJson(status),
      ),
      'deleted': serializer.toJson<bool>(deleted),
    };
  }

  RepairRow copyWith({
    String? id,
    int? number,
    String? customer,
    Value<String?> phone = const Value.absent(),
    String? device,
    String? fault,
    Value<int?> cost = const Value.absent(),
    RepairStatus? status,
    bool? deleted,
  }) => RepairRow(
    id: id ?? this.id,
    number: number ?? this.number,
    customer: customer ?? this.customer,
    phone: phone.present ? phone.value : this.phone,
    device: device ?? this.device,
    fault: fault ?? this.fault,
    cost: cost.present ? cost.value : this.cost,
    status: status ?? this.status,
    deleted: deleted ?? this.deleted,
  );
  RepairRow copyWithCompanion(RepairsCompanion data) {
    return RepairRow(
      id: data.id.present ? data.id.value : this.id,
      number: data.number.present ? data.number.value : this.number,
      customer: data.customer.present ? data.customer.value : this.customer,
      phone: data.phone.present ? data.phone.value : this.phone,
      device: data.device.present ? data.device.value : this.device,
      fault: data.fault.present ? data.fault.value : this.fault,
      cost: data.cost.present ? data.cost.value : this.cost,
      status: data.status.present ? data.status.value : this.status,
      deleted: data.deleted.present ? data.deleted.value : this.deleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RepairRow(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('customer: $customer, ')
          ..write('phone: $phone, ')
          ..write('device: $device, ')
          ..write('fault: $fault, ')
          ..write('cost: $cost, ')
          ..write('status: $status, ')
          ..write('deleted: $deleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    number,
    customer,
    phone,
    device,
    fault,
    cost,
    status,
    deleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RepairRow &&
          other.id == this.id &&
          other.number == this.number &&
          other.customer == this.customer &&
          other.phone == this.phone &&
          other.device == this.device &&
          other.fault == this.fault &&
          other.cost == this.cost &&
          other.status == this.status &&
          other.deleted == this.deleted);
}

class RepairsCompanion extends UpdateCompanion<RepairRow> {
  final Value<String> id;
  final Value<int> number;
  final Value<String> customer;
  final Value<String?> phone;
  final Value<String> device;
  final Value<String> fault;
  final Value<int?> cost;
  final Value<RepairStatus> status;
  final Value<bool> deleted;
  final Value<int> rowid;
  const RepairsCompanion({
    this.id = const Value.absent(),
    this.number = const Value.absent(),
    this.customer = const Value.absent(),
    this.phone = const Value.absent(),
    this.device = const Value.absent(),
    this.fault = const Value.absent(),
    this.cost = const Value.absent(),
    this.status = const Value.absent(),
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RepairsCompanion.insert({
    required String id,
    required int number,
    required String customer,
    this.phone = const Value.absent(),
    required String device,
    required String fault,
    this.cost = const Value.absent(),
    required RepairStatus status,
    this.deleted = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       number = Value(number),
       customer = Value(customer),
       device = Value(device),
       fault = Value(fault),
       status = Value(status);
  static Insertable<RepairRow> custom({
    Expression<String>? id,
    Expression<int>? number,
    Expression<String>? customer,
    Expression<String>? phone,
    Expression<String>? device,
    Expression<String>? fault,
    Expression<int>? cost,
    Expression<String>? status,
    Expression<bool>? deleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (number != null) 'number': number,
      if (customer != null) 'customer': customer,
      if (phone != null) 'phone': phone,
      if (device != null) 'device': device,
      if (fault != null) 'fault': fault,
      if (cost != null) 'cost': cost,
      if (status != null) 'status': status,
      if (deleted != null) 'deleted': deleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RepairsCompanion copyWith({
    Value<String>? id,
    Value<int>? number,
    Value<String>? customer,
    Value<String?>? phone,
    Value<String>? device,
    Value<String>? fault,
    Value<int?>? cost,
    Value<RepairStatus>? status,
    Value<bool>? deleted,
    Value<int>? rowid,
  }) {
    return RepairsCompanion(
      id: id ?? this.id,
      number: number ?? this.number,
      customer: customer ?? this.customer,
      phone: phone ?? this.phone,
      device: device ?? this.device,
      fault: fault ?? this.fault,
      cost: cost ?? this.cost,
      status: status ?? this.status,
      deleted: deleted ?? this.deleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (number.present) {
      map['number'] = Variable<int>(number.value);
    }
    if (customer.present) {
      map['customer'] = Variable<String>(customer.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (device.present) {
      map['device'] = Variable<String>(device.value);
    }
    if (fault.present) {
      map['fault'] = Variable<String>(fault.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(
        $RepairsTable.$converterstatus.toSql(status.value),
      );
    }
    if (deleted.present) {
      map['deleted'] = Variable<bool>(deleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepairsCompanion(')
          ..write('id: $id, ')
          ..write('number: $number, ')
          ..write('customer: $customer, ')
          ..write('phone: $phone, ')
          ..write('device: $device, ')
          ..write('fault: $fault, ')
          ..write('cost: $cost, ')
          ..write('status: $status, ')
          ..write('deleted: $deleted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RepairPaymentsTable extends RepairPayments
    with TableInfo<$RepairPaymentsTable, RepairPayment> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepairPaymentsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES money_operations (id)',
    ),
  );
  static const VerificationMeta _repairIdMeta = const VerificationMeta(
    'repairId',
  );
  @override
  late final GeneratedColumn<String> repairId = GeneratedColumn<String>(
    'repair_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES repairs (id)',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [operationId, repairId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repair_payments';
  @override
  VerificationContext validateIntegrity(
    Insertable<RepairPayment> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('repair_id')) {
      context.handle(
        _repairIdMeta,
        repairId.isAcceptableOrUnknown(data['repair_id']!, _repairIdMeta),
      );
    } else if (isInserting) {
      context.missing(_repairIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {operationId};
  @override
  RepairPayment map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RepairPayment(
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      repairId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repair_id'],
      )!,
    );
  }

  @override
  $RepairPaymentsTable createAlias(String alias) {
    return $RepairPaymentsTable(attachedDatabase, alias);
  }
}

class RepairPayment extends DataClass implements Insertable<RepairPayment> {
  final String operationId;
  final String repairId;
  const RepairPayment({required this.operationId, required this.repairId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['operation_id'] = Variable<String>(operationId);
    map['repair_id'] = Variable<String>(repairId);
    return map;
  }

  RepairPaymentsCompanion toCompanion(bool nullToAbsent) {
    return RepairPaymentsCompanion(
      operationId: Value(operationId),
      repairId: Value(repairId),
    );
  }

  factory RepairPayment.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RepairPayment(
      operationId: serializer.fromJson<String>(json['operationId']),
      repairId: serializer.fromJson<String>(json['repairId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'operationId': serializer.toJson<String>(operationId),
      'repairId': serializer.toJson<String>(repairId),
    };
  }

  RepairPayment copyWith({String? operationId, String? repairId}) =>
      RepairPayment(
        operationId: operationId ?? this.operationId,
        repairId: repairId ?? this.repairId,
      );
  RepairPayment copyWithCompanion(RepairPaymentsCompanion data) {
    return RepairPayment(
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      repairId: data.repairId.present ? data.repairId.value : this.repairId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RepairPayment(')
          ..write('operationId: $operationId, ')
          ..write('repairId: $repairId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(operationId, repairId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RepairPayment &&
          other.operationId == this.operationId &&
          other.repairId == this.repairId);
}

class RepairPaymentsCompanion extends UpdateCompanion<RepairPayment> {
  final Value<String> operationId;
  final Value<String> repairId;
  final Value<int> rowid;
  const RepairPaymentsCompanion({
    this.operationId = const Value.absent(),
    this.repairId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RepairPaymentsCompanion.insert({
    required String operationId,
    required String repairId,
    this.rowid = const Value.absent(),
  }) : operationId = Value(operationId),
       repairId = Value(repairId);
  static Insertable<RepairPayment> custom({
    Expression<String>? operationId,
    Expression<String>? repairId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (operationId != null) 'operation_id': operationId,
      if (repairId != null) 'repair_id': repairId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RepairPaymentsCompanion copyWith({
    Value<String>? operationId,
    Value<String>? repairId,
    Value<int>? rowid,
  }) {
    return RepairPaymentsCompanion(
      operationId: operationId ?? this.operationId,
      repairId: repairId ?? this.repairId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (repairId.present) {
      map['repair_id'] = Variable<String>(repairId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepairPaymentsCompanion(')
          ..write('operationId: $operationId, ')
          ..write('repairId: $repairId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RepairEventsTable extends RepairEvents
    with TableInfo<$RepairEventsTable, RepairEventRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RepairEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _repairIdMeta = const VerificationMeta(
    'repairId',
  );
  @override
  late final GeneratedColumn<String> repairId = GeneratedColumn<String>(
    'repair_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES repairs (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<RepairEvent, String> event =
      GeneratedColumn<String>(
        'event',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<RepairEvent>($RepairEventsTable.$converterevent);
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _costMeta = const VerificationMeta('cost');
  @override
  late final GeneratedColumn<int> cost = GeneratedColumn<int>(
    'cost',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, repairId, event, at, userId, cost];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'repair_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<RepairEventRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('repair_id')) {
      context.handle(
        _repairIdMeta,
        repairId.isAcceptableOrUnknown(data['repair_id']!, _repairIdMeta),
      );
    } else if (isInserting) {
      context.missing(_repairIdMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('cost')) {
      context.handle(
        _costMeta,
        cost.isAcceptableOrUnknown(data['cost']!, _costMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  RepairEventRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RepairEventRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      repairId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}repair_id'],
      )!,
      event: $RepairEventsTable.$converterevent.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}event'],
        )!,
      ),
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      cost: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cost'],
      ),
    );
  }

  @override
  $RepairEventsTable createAlias(String alias) {
    return $RepairEventsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<RepairEvent, String, String> $converterevent =
      const EnumNameConverter<RepairEvent>(RepairEvent.values);
}

class RepairEventRow extends DataClass implements Insertable<RepairEventRow> {
  final int id;
  final String repairId;
  final RepairEvent event;
  final int at;
  final String userId;

  /// What was agreed on after it.
  final int? cost;
  const RepairEventRow({
    required this.id,
    required this.repairId,
    required this.event,
    required this.at,
    required this.userId,
    this.cost,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['repair_id'] = Variable<String>(repairId);
    {
      map['event'] = Variable<String>(
        $RepairEventsTable.$converterevent.toSql(event),
      );
    }
    map['at'] = Variable<int>(at);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || cost != null) {
      map['cost'] = Variable<int>(cost);
    }
    return map;
  }

  RepairEventsCompanion toCompanion(bool nullToAbsent) {
    return RepairEventsCompanion(
      id: Value(id),
      repairId: Value(repairId),
      event: Value(event),
      at: Value(at),
      userId: Value(userId),
      cost: cost == null && nullToAbsent ? const Value.absent() : Value(cost),
    );
  }

  factory RepairEventRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RepairEventRow(
      id: serializer.fromJson<int>(json['id']),
      repairId: serializer.fromJson<String>(json['repairId']),
      event: $RepairEventsTable.$converterevent.fromJson(
        serializer.fromJson<String>(json['event']),
      ),
      at: serializer.fromJson<int>(json['at']),
      userId: serializer.fromJson<String>(json['userId']),
      cost: serializer.fromJson<int?>(json['cost']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'repairId': serializer.toJson<String>(repairId),
      'event': serializer.toJson<String>(
        $RepairEventsTable.$converterevent.toJson(event),
      ),
      'at': serializer.toJson<int>(at),
      'userId': serializer.toJson<String>(userId),
      'cost': serializer.toJson<int?>(cost),
    };
  }

  RepairEventRow copyWith({
    int? id,
    String? repairId,
    RepairEvent? event,
    int? at,
    String? userId,
    Value<int?> cost = const Value.absent(),
  }) => RepairEventRow(
    id: id ?? this.id,
    repairId: repairId ?? this.repairId,
    event: event ?? this.event,
    at: at ?? this.at,
    userId: userId ?? this.userId,
    cost: cost.present ? cost.value : this.cost,
  );
  RepairEventRow copyWithCompanion(RepairEventsCompanion data) {
    return RepairEventRow(
      id: data.id.present ? data.id.value : this.id,
      repairId: data.repairId.present ? data.repairId.value : this.repairId,
      event: data.event.present ? data.event.value : this.event,
      at: data.at.present ? data.at.value : this.at,
      userId: data.userId.present ? data.userId.value : this.userId,
      cost: data.cost.present ? data.cost.value : this.cost,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RepairEventRow(')
          ..write('id: $id, ')
          ..write('repairId: $repairId, ')
          ..write('event: $event, ')
          ..write('at: $at, ')
          ..write('userId: $userId, ')
          ..write('cost: $cost')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, repairId, event, at, userId, cost);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RepairEventRow &&
          other.id == this.id &&
          other.repairId == this.repairId &&
          other.event == this.event &&
          other.at == this.at &&
          other.userId == this.userId &&
          other.cost == this.cost);
}

class RepairEventsCompanion extends UpdateCompanion<RepairEventRow> {
  final Value<int> id;
  final Value<String> repairId;
  final Value<RepairEvent> event;
  final Value<int> at;
  final Value<String> userId;
  final Value<int?> cost;
  const RepairEventsCompanion({
    this.id = const Value.absent(),
    this.repairId = const Value.absent(),
    this.event = const Value.absent(),
    this.at = const Value.absent(),
    this.userId = const Value.absent(),
    this.cost = const Value.absent(),
  });
  RepairEventsCompanion.insert({
    this.id = const Value.absent(),
    required String repairId,
    required RepairEvent event,
    required int at,
    required String userId,
    this.cost = const Value.absent(),
  }) : repairId = Value(repairId),
       event = Value(event),
       at = Value(at),
       userId = Value(userId);
  static Insertable<RepairEventRow> custom({
    Expression<int>? id,
    Expression<String>? repairId,
    Expression<String>? event,
    Expression<int>? at,
    Expression<String>? userId,
    Expression<int>? cost,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (repairId != null) 'repair_id': repairId,
      if (event != null) 'event': event,
      if (at != null) 'at': at,
      if (userId != null) 'user_id': userId,
      if (cost != null) 'cost': cost,
    });
  }

  RepairEventsCompanion copyWith({
    Value<int>? id,
    Value<String>? repairId,
    Value<RepairEvent>? event,
    Value<int>? at,
    Value<String>? userId,
    Value<int?>? cost,
  }) {
    return RepairEventsCompanion(
      id: id ?? this.id,
      repairId: repairId ?? this.repairId,
      event: event ?? this.event,
      at: at ?? this.at,
      userId: userId ?? this.userId,
      cost: cost ?? this.cost,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (repairId.present) {
      map['repair_id'] = Variable<String>(repairId.value);
    }
    if (event.present) {
      map['event'] = Variable<String>(
        $RepairEventsTable.$converterevent.toSql(event.value),
      );
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (cost.present) {
      map['cost'] = Variable<int>(cost.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RepairEventsCompanion(')
          ..write('id: $id, ')
          ..write('repairId: $repairId, ')
          ..write('event: $event, ')
          ..write('at: $at, ')
          ..write('userId: $userId, ')
          ..write('cost: $cost')
          ..write(')'))
        .toString();
  }
}

class $UserActionsTable extends UserActions
    with TableInfo<$UserActionsTable, UserActionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $UserActionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<UserAction, String> action =
      GeneratedColumn<String>(
        'action',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<UserAction>($UserActionsTable.$converteraction);
  static const VerificationMeta _subjectMeta = const VerificationMeta(
    'subject',
  );
  @override
  late final GeneratedColumn<String> subject = GeneratedColumn<String>(
    'subject',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, userId, at, action, subject];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'user_actions';
  @override
  VerificationContext validateIntegrity(
    Insertable<UserActionRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('subject')) {
      context.handle(
        _subjectMeta,
        subject.isAcceptableOrUnknown(data['subject']!, _subjectMeta),
      );
    } else if (isInserting) {
      context.missing(_subjectMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  UserActionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return UserActionRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      action: $UserActionsTable.$converteraction.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}action'],
        )!,
      ),
      subject: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}subject'],
      )!,
    );
  }

  @override
  $UserActionsTable createAlias(String alias) {
    return $UserActionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<UserAction, String, String> $converteraction =
      const EnumNameConverter<UserAction>(UserAction.values);
}

class UserActionRow extends DataClass implements Insertable<UserActionRow> {
  final int id;
  final String userId;
  final int at;
  final UserAction action;

  /// The name of what it was done to, as it was then.
  final String subject;
  const UserActionRow({
    required this.id,
    required this.userId,
    required this.at,
    required this.action,
    required this.subject,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['user_id'] = Variable<String>(userId);
    map['at'] = Variable<int>(at);
    {
      map['action'] = Variable<String>(
        $UserActionsTable.$converteraction.toSql(action),
      );
    }
    map['subject'] = Variable<String>(subject);
    return map;
  }

  UserActionsCompanion toCompanion(bool nullToAbsent) {
    return UserActionsCompanion(
      id: Value(id),
      userId: Value(userId),
      at: Value(at),
      action: Value(action),
      subject: Value(subject),
    );
  }

  factory UserActionRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return UserActionRow(
      id: serializer.fromJson<int>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      at: serializer.fromJson<int>(json['at']),
      action: $UserActionsTable.$converteraction.fromJson(
        serializer.fromJson<String>(json['action']),
      ),
      subject: serializer.fromJson<String>(json['subject']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'userId': serializer.toJson<String>(userId),
      'at': serializer.toJson<int>(at),
      'action': serializer.toJson<String>(
        $UserActionsTable.$converteraction.toJson(action),
      ),
      'subject': serializer.toJson<String>(subject),
    };
  }

  UserActionRow copyWith({
    int? id,
    String? userId,
    int? at,
    UserAction? action,
    String? subject,
  }) => UserActionRow(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    at: at ?? this.at,
    action: action ?? this.action,
    subject: subject ?? this.subject,
  );
  UserActionRow copyWithCompanion(UserActionsCompanion data) {
    return UserActionRow(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      at: data.at.present ? data.at.value : this.at,
      action: data.action.present ? data.action.value : this.action,
      subject: data.subject.present ? data.subject.value : this.subject,
    );
  }

  @override
  String toString() {
    return (StringBuffer('UserActionRow(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('at: $at, ')
          ..write('action: $action, ')
          ..write('subject: $subject')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, userId, at, action, subject);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is UserActionRow &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.at == this.at &&
          other.action == this.action &&
          other.subject == this.subject);
}

class UserActionsCompanion extends UpdateCompanion<UserActionRow> {
  final Value<int> id;
  final Value<String> userId;
  final Value<int> at;
  final Value<UserAction> action;
  final Value<String> subject;
  const UserActionsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.at = const Value.absent(),
    this.action = const Value.absent(),
    this.subject = const Value.absent(),
  });
  UserActionsCompanion.insert({
    this.id = const Value.absent(),
    required String userId,
    required int at,
    required UserAction action,
    required String subject,
  }) : userId = Value(userId),
       at = Value(at),
       action = Value(action),
       subject = Value(subject);
  static Insertable<UserActionRow> custom({
    Expression<int>? id,
    Expression<String>? userId,
    Expression<int>? at,
    Expression<String>? action,
    Expression<String>? subject,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (at != null) 'at': at,
      if (action != null) 'action': action,
      if (subject != null) 'subject': subject,
    });
  }

  UserActionsCompanion copyWith({
    Value<int>? id,
    Value<String>? userId,
    Value<int>? at,
    Value<UserAction>? action,
    Value<String>? subject,
  }) {
    return UserActionsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      at: at ?? this.at,
      action: action ?? this.action,
      subject: subject ?? this.subject,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (action.present) {
      map['action'] = Variable<String>(
        $UserActionsTable.$converteraction.toSql(action.value),
      );
    }
    if (subject.present) {
      map['subject'] = Variable<String>(subject.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('UserActionsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('at: $at, ')
          ..write('action: $action, ')
          ..write('subject: $subject')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [name, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {name};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String name;
  final String value;
  const Setting({required this.name, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['name'] = Variable<String>(name);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(name: Value(name), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
      name: serializer.fromJson<String>(json['name']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'name': serializer.toJson<String>(name),
      'value': serializer.toJson<String>(value),
    };
  }

  Setting copyWith({String? name, String? value}) =>
      Setting(name: name ?? this.name, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      name: data.name.present ? data.name.value : this.name,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
          ..write('name: $name, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(name, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Setting &&
          other.name == this.name &&
          other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> name;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.name = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String name,
    required String value,
    this.rowid = const Value.absent(),
  }) : name = Value(name),
       value = Value(value);
  static Insertable<Setting> custom({
    Expression<String>? name,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (name != null) 'name': name,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SettingsCompanion copyWith({
    Value<String>? name,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
      name: name ?? this.name,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SettingsCompanion(')
          ..write('name: $name, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhonesTable extends Phones with TableInfo<$PhonesTable, Phone> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhonesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _secretHashMeta = const VerificationMeta(
    'secretHash',
  );
  @override
  late final GeneratedColumn<String> secretHash = GeneratedColumn<String>(
    'secret_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES users (id)',
    ),
  );
  static const VerificationMeta _ownerMeta = const VerificationMeta('owner');
  @override
  late final GeneratedColumn<bool> owner = GeneratedColumn<bool>(
    'owner',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("owner" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pairedAtMeta = const VerificationMeta(
    'pairedAt',
  );
  @override
  late final GeneratedColumn<int> pairedAt = GeneratedColumn<int>(
    'paired_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _seenAtMeta = const VerificationMeta('seenAt');
  @override
  late final GeneratedColumn<int> seenAt = GeneratedColumn<int>(
    'seen_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    secretHash,
    userId,
    owner,
    pairedAt,
    seenAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'phones';
  @override
  VerificationContext validateIntegrity(
    Insertable<Phone> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('secret_hash')) {
      context.handle(
        _secretHashMeta,
        secretHash.isAcceptableOrUnknown(data['secret_hash']!, _secretHashMeta),
      );
    } else if (isInserting) {
      context.missing(_secretHashMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    }
    if (data.containsKey('owner')) {
      context.handle(
        _ownerMeta,
        owner.isAcceptableOrUnknown(data['owner']!, _ownerMeta),
      );
    }
    if (data.containsKey('paired_at')) {
      context.handle(
        _pairedAtMeta,
        pairedAt.isAcceptableOrUnknown(data['paired_at']!, _pairedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_pairedAtMeta);
    }
    if (data.containsKey('seen_at')) {
      context.handle(
        _seenAtMeta,
        seenAt.isAcceptableOrUnknown(data['seen_at']!, _seenAtMeta),
      );
    } else if (isInserting) {
      context.missing(_seenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Phone map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Phone(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      secretHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secret_hash'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      ),
      owner: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}owner'],
      )!,
      pairedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paired_at'],
      )!,
      seenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}seen_at'],
      )!,
    );
  }

  @override
  $PhonesTable createAlias(String alias) {
    return $PhonesTable(attachedDatabase, alias);
  }
}

class Phone extends DataClass implements Insertable<Phone> {
  final String id;

  /// What it is, as it named itself.
  final String name;

  /// SHA-256 of what only the phone knows.
  final String secretHash;

  /// Who is signed in on it.
  final String? userId;

  /// The shop owner's: it sees everything and records nothing.
  final bool owner;
  final int pairedAt;
  final int seenAt;
  const Phone({
    required this.id,
    required this.name,
    required this.secretHash,
    this.userId,
    required this.owner,
    required this.pairedAt,
    required this.seenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['secret_hash'] = Variable<String>(secretHash);
    if (!nullToAbsent || userId != null) {
      map['user_id'] = Variable<String>(userId);
    }
    map['owner'] = Variable<bool>(owner);
    map['paired_at'] = Variable<int>(pairedAt);
    map['seen_at'] = Variable<int>(seenAt);
    return map;
  }

  PhonesCompanion toCompanion(bool nullToAbsent) {
    return PhonesCompanion(
      id: Value(id),
      name: Value(name),
      secretHash: Value(secretHash),
      userId: userId == null && nullToAbsent
          ? const Value.absent()
          : Value(userId),
      owner: Value(owner),
      pairedAt: Value(pairedAt),
      seenAt: Value(seenAt),
    );
  }

  factory Phone.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Phone(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      secretHash: serializer.fromJson<String>(json['secretHash']),
      userId: serializer.fromJson<String?>(json['userId']),
      owner: serializer.fromJson<bool>(json['owner']),
      pairedAt: serializer.fromJson<int>(json['pairedAt']),
      seenAt: serializer.fromJson<int>(json['seenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'secretHash': serializer.toJson<String>(secretHash),
      'userId': serializer.toJson<String?>(userId),
      'owner': serializer.toJson<bool>(owner),
      'pairedAt': serializer.toJson<int>(pairedAt),
      'seenAt': serializer.toJson<int>(seenAt),
    };
  }

  Phone copyWith({
    String? id,
    String? name,
    String? secretHash,
    Value<String?> userId = const Value.absent(),
    bool? owner,
    int? pairedAt,
    int? seenAt,
  }) => Phone(
    id: id ?? this.id,
    name: name ?? this.name,
    secretHash: secretHash ?? this.secretHash,
    userId: userId.present ? userId.value : this.userId,
    owner: owner ?? this.owner,
    pairedAt: pairedAt ?? this.pairedAt,
    seenAt: seenAt ?? this.seenAt,
  );
  Phone copyWithCompanion(PhonesCompanion data) {
    return Phone(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      secretHash: data.secretHash.present
          ? data.secretHash.value
          : this.secretHash,
      userId: data.userId.present ? data.userId.value : this.userId,
      owner: data.owner.present ? data.owner.value : this.owner,
      pairedAt: data.pairedAt.present ? data.pairedAt.value : this.pairedAt,
      seenAt: data.seenAt.present ? data.seenAt.value : this.seenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Phone(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('secretHash: $secretHash, ')
          ..write('userId: $userId, ')
          ..write('owner: $owner, ')
          ..write('pairedAt: $pairedAt, ')
          ..write('seenAt: $seenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, secretHash, userId, owner, pairedAt, seenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Phone &&
          other.id == this.id &&
          other.name == this.name &&
          other.secretHash == this.secretHash &&
          other.userId == this.userId &&
          other.owner == this.owner &&
          other.pairedAt == this.pairedAt &&
          other.seenAt == this.seenAt);
}

class PhonesCompanion extends UpdateCompanion<Phone> {
  final Value<String> id;
  final Value<String> name;
  final Value<String> secretHash;
  final Value<String?> userId;
  final Value<bool> owner;
  final Value<int> pairedAt;
  final Value<int> seenAt;
  final Value<int> rowid;
  const PhonesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.secretHash = const Value.absent(),
    this.userId = const Value.absent(),
    this.owner = const Value.absent(),
    this.pairedAt = const Value.absent(),
    this.seenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhonesCompanion.insert({
    required String id,
    required String name,
    required String secretHash,
    this.userId = const Value.absent(),
    this.owner = const Value.absent(),
    required int pairedAt,
    required int seenAt,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       secretHash = Value(secretHash),
       pairedAt = Value(pairedAt),
       seenAt = Value(seenAt);
  static Insertable<Phone> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? secretHash,
    Expression<String>? userId,
    Expression<bool>? owner,
    Expression<int>? pairedAt,
    Expression<int>? seenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (secretHash != null) 'secret_hash': secretHash,
      if (userId != null) 'user_id': userId,
      if (owner != null) 'owner': owner,
      if (pairedAt != null) 'paired_at': pairedAt,
      if (seenAt != null) 'seen_at': seenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhonesCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<String>? secretHash,
    Value<String?>? userId,
    Value<bool>? owner,
    Value<int>? pairedAt,
    Value<int>? seenAt,
    Value<int>? rowid,
  }) {
    return PhonesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      secretHash: secretHash ?? this.secretHash,
      userId: userId ?? this.userId,
      owner: owner ?? this.owner,
      pairedAt: pairedAt ?? this.pairedAt,
      seenAt: seenAt ?? this.seenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (secretHash.present) {
      map['secret_hash'] = Variable<String>(secretHash.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (owner.present) {
      map['owner'] = Variable<bool>(owner.value);
    }
    if (pairedAt.present) {
      map['paired_at'] = Variable<int>(pairedAt.value);
    }
    if (seenAt.present) {
      map['seen_at'] = Variable<int>(seenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhonesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('secretHash: $secretHash, ')
          ..write('userId: $userId, ')
          ..write('owner: $owner, ')
          ..write('pairedAt: $pairedAt, ')
          ..write('seenAt: $seenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PhoneRequestsTable extends PhoneRequests
    with TableInfo<$PhoneRequestsTable, PhoneRequest> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PhoneRequestsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _phoneIdMeta = const VerificationMeta(
    'phoneId',
  );
  @override
  late final GeneratedColumn<String> phoneId = GeneratedColumn<String>(
    'phone_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _atMeta = const VerificationMeta('at');
  @override
  late final GeneratedColumn<int> at = GeneratedColumn<int>(
    'at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _answerMeta = const VerificationMeta('answer');
  @override
  late final GeneratedColumn<String> answer = GeneratedColumn<String>(
    'answer',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, phoneId, at, answer];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'phone_requests';
  @override
  VerificationContext validateIntegrity(
    Insertable<PhoneRequest> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('phone_id')) {
      context.handle(
        _phoneIdMeta,
        phoneId.isAcceptableOrUnknown(data['phone_id']!, _phoneIdMeta),
      );
    } else if (isInserting) {
      context.missing(_phoneIdMeta);
    }
    if (data.containsKey('at')) {
      context.handle(_atMeta, at.isAcceptableOrUnknown(data['at']!, _atMeta));
    } else if (isInserting) {
      context.missing(_atMeta);
    }
    if (data.containsKey('answer')) {
      context.handle(
        _answerMeta,
        answer.isAcceptableOrUnknown(data['answer']!, _answerMeta),
      );
    } else if (isInserting) {
      context.missing(_answerMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PhoneRequest map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PhoneRequest(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      phoneId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phone_id'],
      )!,
      at: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}at'],
      )!,
      answer: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}answer'],
      )!,
    );
  }

  @override
  $PhoneRequestsTable createAlias(String alias) {
    return $PhoneRequestsTable(attachedDatabase, alias);
  }
}

class PhoneRequest extends DataClass implements Insertable<PhoneRequest> {
  final String id;

  /// Not a reference: it outlives a cancelled phone.
  final String phoneId;
  final int at;

  /// JSON.
  final String answer;
  const PhoneRequest({
    required this.id,
    required this.phoneId,
    required this.at,
    required this.answer,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['phone_id'] = Variable<String>(phoneId);
    map['at'] = Variable<int>(at);
    map['answer'] = Variable<String>(answer);
    return map;
  }

  PhoneRequestsCompanion toCompanion(bool nullToAbsent) {
    return PhoneRequestsCompanion(
      id: Value(id),
      phoneId: Value(phoneId),
      at: Value(at),
      answer: Value(answer),
    );
  }

  factory PhoneRequest.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PhoneRequest(
      id: serializer.fromJson<String>(json['id']),
      phoneId: serializer.fromJson<String>(json['phoneId']),
      at: serializer.fromJson<int>(json['at']),
      answer: serializer.fromJson<String>(json['answer']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'phoneId': serializer.toJson<String>(phoneId),
      'at': serializer.toJson<int>(at),
      'answer': serializer.toJson<String>(answer),
    };
  }

  PhoneRequest copyWith({
    String? id,
    String? phoneId,
    int? at,
    String? answer,
  }) => PhoneRequest(
    id: id ?? this.id,
    phoneId: phoneId ?? this.phoneId,
    at: at ?? this.at,
    answer: answer ?? this.answer,
  );
  PhoneRequest copyWithCompanion(PhoneRequestsCompanion data) {
    return PhoneRequest(
      id: data.id.present ? data.id.value : this.id,
      phoneId: data.phoneId.present ? data.phoneId.value : this.phoneId,
      at: data.at.present ? data.at.value : this.at,
      answer: data.answer.present ? data.answer.value : this.answer,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PhoneRequest(')
          ..write('id: $id, ')
          ..write('phoneId: $phoneId, ')
          ..write('at: $at, ')
          ..write('answer: $answer')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, phoneId, at, answer);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PhoneRequest &&
          other.id == this.id &&
          other.phoneId == this.phoneId &&
          other.at == this.at &&
          other.answer == this.answer);
}

class PhoneRequestsCompanion extends UpdateCompanion<PhoneRequest> {
  final Value<String> id;
  final Value<String> phoneId;
  final Value<int> at;
  final Value<String> answer;
  final Value<int> rowid;
  const PhoneRequestsCompanion({
    this.id = const Value.absent(),
    this.phoneId = const Value.absent(),
    this.at = const Value.absent(),
    this.answer = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PhoneRequestsCompanion.insert({
    required String id,
    required String phoneId,
    required int at,
    required String answer,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       phoneId = Value(phoneId),
       at = Value(at),
       answer = Value(answer);
  static Insertable<PhoneRequest> custom({
    Expression<String>? id,
    Expression<String>? phoneId,
    Expression<int>? at,
    Expression<String>? answer,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (phoneId != null) 'phone_id': phoneId,
      if (at != null) 'at': at,
      if (answer != null) 'answer': answer,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PhoneRequestsCompanion copyWith({
    Value<String>? id,
    Value<String>? phoneId,
    Value<int>? at,
    Value<String>? answer,
    Value<int>? rowid,
  }) {
    return PhoneRequestsCompanion(
      id: id ?? this.id,
      phoneId: phoneId ?? this.phoneId,
      at: at ?? this.at,
      answer: answer ?? this.answer,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (phoneId.present) {
      map['phone_id'] = Variable<String>(phoneId.value);
    }
    if (at.present) {
      map['at'] = Variable<int>(at.value);
    }
    if (answer.present) {
      map['answer'] = Variable<String>(answer.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PhoneRequestsCompanion(')
          ..write('id: $id, ')
          ..write('phoneId: $phoneId, ')
          ..write('at: $at, ')
          ..write('answer: $answer, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$FonkhanaDatabase extends GeneratedDatabase {
  _$FonkhanaDatabase(QueryExecutor e) : super(e);
  $FonkhanaDatabaseManager get managers => $FonkhanaDatabaseManager(this);
  late final $UsersTable users = $UsersTable(this);
  late final $UserPermissionsTable userPermissions = $UserPermissionsTable(
    this,
  );
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $CustomersTable customers = $CustomersTable(this);
  late final $MoneyOperationsTable moneyOperations = $MoneyOperationsTable(
    this,
  );
  late final $MoneyEntriesTable moneyEntries = $MoneyEntriesTable(this);
  late final $DayClosingsTable dayClosings = $DayClosingsTable(this);
  late final $DayClosingLinesTable dayClosingLines = $DayClosingLinesTable(
    this,
  );
  late final $ProductsTable products = $ProductsTable(this);
  late final $ProductPiecesTable productPieces = $ProductPiecesTable(this);
  late final $StockMovementsTable stockMovements = $StockMovementsTable(this);
  late final $SalesTable sales = $SalesTable(this);
  late final $SaleItemsTable saleItems = $SaleItemsTable(this);
  late final $RepairsTable repairs = $RepairsTable(this);
  late final $RepairPaymentsTable repairPayments = $RepairPaymentsTable(this);
  late final $RepairEventsTable repairEvents = $RepairEventsTable(this);
  late final $UserActionsTable userActions = $UserActionsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $PhonesTable phones = $PhonesTable(this);
  late final $PhoneRequestsTable phoneRequests = $PhoneRequestsTable(this);
  late final Index operationsByTime = Index(
    'operations_by_time',
    'CREATE INDEX operations_by_time ON money_operations (at)',
  );
  late final Index entriesByAccount = Index(
    'entries_by_account',
    'CREATE INDEX entries_by_account ON money_entries (account_id)',
  );
  late final Index entriesSum = Index(
    'entries_sum',
    'CREATE INDEX entries_sum ON money_entries (account_id, amount)',
  );
  late final Index entriesOwed = Index(
    'entries_owed',
    'CREATE INDEX entries_owed ON money_entries (customer_id, amount)',
  );
  late final Index entriesByOperation = Index(
    'entries_by_operation',
    'CREATE INDEX entries_by_operation ON money_entries (operation_id)',
  );
  late final Index piecesBySerial = Index(
    'pieces_by_serial',
    'CREATE INDEX pieces_by_serial ON product_pieces (serial)',
  );
  late final Index piecesByProduct = Index(
    'pieces_by_product',
    'CREATE INDEX pieces_by_product ON product_pieces (product_id)',
  );
  late final Index stockByProduct = Index(
    'stock_by_product',
    'CREATE INDEX stock_by_product ON stock_movements (product_id)',
  );
  late final Index stockByPiece = Index(
    'stock_by_piece',
    'CREATE INDEX stock_by_piece ON stock_movements (piece_id)',
  );
  late final Index stockByOperation = Index(
    'stock_by_operation',
    'CREATE INDEX stock_by_operation ON stock_movements (operation_id)',
  );
  late final Index saleItemsBySale = Index(
    'sale_items_by_sale',
    'CREATE INDEX sale_items_by_sale ON sale_items (sale_id)',
  );
  late final Index saleItemsByReturn = Index(
    'sale_items_by_return',
    'CREATE INDEX sale_items_by_return ON sale_items (returns_item)',
  );
  late final Index repairPaymentsByRepair = Index(
    'repair_payments_by_repair',
    'CREATE INDEX repair_payments_by_repair ON repair_payments (repair_id)',
  );
  late final Index repairEventsByRepair = Index(
    'repair_events_by_repair',
    'CREATE INDEX repair_events_by_repair ON repair_events (repair_id)',
  );
  late final Index userActionsByUser = Index(
    'user_actions_by_user',
    'CREATE INDEX user_actions_by_user ON user_actions (user_id, at)',
  );
  late final Index phoneRequestsByTime = Index(
    'phone_requests_by_time',
    'CREATE INDEX phone_requests_by_time ON phone_requests (at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    users,
    userPermissions,
    accounts,
    customers,
    moneyOperations,
    moneyEntries,
    dayClosings,
    dayClosingLines,
    products,
    productPieces,
    stockMovements,
    sales,
    saleItems,
    repairs,
    repairPayments,
    repairEvents,
    userActions,
    settings,
    phones,
    phoneRequests,
    operationsByTime,
    entriesByAccount,
    entriesSum,
    entriesOwed,
    entriesByOperation,
    piecesBySerial,
    piecesByProduct,
    stockByProduct,
    stockByPiece,
    stockByOperation,
    saleItemsBySale,
    saleItemsByReturn,
    repairPaymentsByRepair,
    repairEventsByRepair,
    userActionsByUser,
    phoneRequestsByTime,
  ];
}

typedef $$UsersTableCreateCompanionBuilder = UsersCompanion Function({
  required String id,
  required String username,
  required String name,
  required String passwordHash,
  Value<bool> isAdmin,
  Value<bool> active,
  Value<bool> deleted,
  Value<int> rowid,
});
typedef $$UsersTableUpdateCompanionBuilder = UsersCompanion Function({
  Value<String> id,
  Value<String> username,
  Value<String> name,
  Value<String> passwordHash,
  Value<bool> isAdmin,
  Value<bool> active,
  Value<bool> deleted,
  Value<int> rowid,
});

final class $$UsersTableReferences
    extends BaseReferences<_$FonkhanaDatabase, $UsersTable, User> {
  $$UsersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$UserPermissionsTable, List<UserPermission>>
  _userPermissionsRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.userPermissions,
        aliasName: 'users__id__user_permissions__user_id',
      );

  $$UserPermissionsTableProcessedTableManager get userPermissionsRefs {
    final manager = $$UserPermissionsTableTableManager(
      $_db,
      $_db.userPermissions,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _userPermissionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$MoneyOperationsTable, List<MoneyOperation>>
  _moneyOperationsRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.moneyOperations,
        aliasName: 'users__id__money_operations__user_id',
      );

  $$MoneyOperationsTableProcessedTableManager get moneyOperationsRefs {
    final manager = $$MoneyOperationsTableTableManager(
      $_db,
      $_db.moneyOperations,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _moneyOperationsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DayClosingsTable, List<DayClosing>>
  _dayClosingsRefsTable(_$FonkhanaDatabase db) => MultiTypedResultKey.fromTable(
    db.dayClosings,
    aliasName: 'users__id__day_closings__user_id',
  );

  $$DayClosingsTableProcessedTableManager get dayClosingsRefs {
    final manager = $$DayClosingsTableTableManager(
      $_db,
      $_db.dayClosings,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_dayClosingsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.stockMovements,
        aliasName: 'users__id__stock_movements__user_id',
      );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RepairEventsTable, List<RepairEventRow>>
  _repairEventsRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.repairEvents,
        aliasName: 'users__id__repair_events__user_id',
      );

  $$RepairEventsTableProcessedTableManager get repairEventsRefs {
    final manager = $$RepairEventsTableTableManager(
      $_db,
      $_db.repairEvents,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_repairEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$UserActionsTable, List<UserActionRow>>
  _userActionsRefsTable(_$FonkhanaDatabase db) => MultiTypedResultKey.fromTable(
    db.userActions,
    aliasName: 'users__id__user_actions__user_id',
  );

  $$UserActionsTableProcessedTableManager get userActionsRefs {
    final manager = $$UserActionsTableTableManager(
      $_db,
      $_db.userActions,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_userActionsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PhonesTable, List<Phone>> _phonesRefsTable(
    _$FonkhanaDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.phones,
    aliasName: 'users__id__phones__user_id',
  );

  $$PhonesTableProcessedTableManager get phonesRefs {
    final manager = $$PhonesTableTableManager(
      $_db,
      $_db.phones,
    ).filter((f) => f.userId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_phonesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$UsersTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $UsersTable> {
  $$UsersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isAdmin => $composableBuilder(
    column: $table.isAdmin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> userPermissionsRefs(
    Expression<bool> Function($$UserPermissionsTableFilterComposer f) f,
  ) {
    final $$UserPermissionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userPermissions,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserPermissionsTableFilterComposer(
            $db: $db,
            $table: $db.userPermissions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> moneyOperationsRefs(
    Expression<bool> Function($$MoneyOperationsTableFilterComposer f) f,
  ) {
    final $$MoneyOperationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableFilterComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dayClosingsRefs(
    Expression<bool> Function($$DayClosingsTableFilterComposer f) f,
  ) {
    final $$DayClosingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayClosings,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayClosingsTableFilterComposer(
            $db: $db,
            $table: $db.dayClosings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> repairEventsRefs(
    Expression<bool> Function($$RepairEventsTableFilterComposer f) f,
  ) {
    final $$RepairEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repairEvents,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairEventsTableFilterComposer(
            $db: $db,
            $table: $db.repairEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> userActionsRefs(
    Expression<bool> Function($$UserActionsTableFilterComposer f) f,
  ) {
    final $$UserActionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userActions,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserActionsTableFilterComposer(
            $db: $db,
            $table: $db.userActions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> phonesRefs(
    Expression<bool> Function($$PhonesTableFilterComposer f) f,
  ) {
    final $$PhonesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.phones,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhonesTableFilterComposer(
            $db: $db,
            $table: $db.phones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $UsersTable> {
  $$UsersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get username => $composableBuilder(
    column: $table.username,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isAdmin => $composableBuilder(
    column: $table.isAdmin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$UsersTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $UsersTable> {
  $$UsersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get username =>
      $composableBuilder(column: $table.username, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get passwordHash => $composableBuilder(
    column: $table.passwordHash,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isAdmin =>
      $composableBuilder(column: $table.isAdmin, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  Expression<T> userPermissionsRefs<T extends Object>(
    Expression<T> Function($$UserPermissionsTableAnnotationComposer a) f,
  ) {
    final $$UserPermissionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userPermissions,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserPermissionsTableAnnotationComposer(
            $db: $db,
            $table: $db.userPermissions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> moneyOperationsRefs<T extends Object>(
    Expression<T> Function($$MoneyOperationsTableAnnotationComposer a) f,
  ) {
    final $$MoneyOperationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableAnnotationComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dayClosingsRefs<T extends Object>(
    Expression<T> Function($$DayClosingsTableAnnotationComposer a) f,
  ) {
    final $$DayClosingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayClosings,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayClosingsTableAnnotationComposer(
            $db: $db,
            $table: $db.dayClosings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> repairEventsRefs<T extends Object>(
    Expression<T> Function($$RepairEventsTableAnnotationComposer a) f,
  ) {
    final $$RepairEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repairEvents,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.repairEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> userActionsRefs<T extends Object>(
    Expression<T> Function($$UserActionsTableAnnotationComposer a) f,
  ) {
    final $$UserActionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.userActions,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UserActionsTableAnnotationComposer(
            $db: $db,
            $table: $db.userActions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> phonesRefs<T extends Object>(
    Expression<T> Function($$PhonesTableAnnotationComposer a) f,
  ) {
    final $$PhonesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.phones,
      getReferencedColumn: (t) => t.userId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PhonesTableAnnotationComposer(
            $db: $db,
            $table: $db.phones,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$UsersTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $UsersTable,
          User,
          $$UsersTableFilterComposer,
          $$UsersTableOrderingComposer,
          $$UsersTableAnnotationComposer,
          $$UsersTableCreateCompanionBuilder,
          $$UsersTableUpdateCompanionBuilder,
          (User, $$UsersTableReferences),
          User,
          PrefetchHooks Function({
            bool userPermissionsRefs,
            bool moneyOperationsRefs,
            bool dayClosingsRefs,
            bool stockMovementsRefs,
            bool repairEventsRefs,
            bool userActionsRefs,
            bool phonesRefs,
          })
        > {
  $$UsersTableTableManager(_$FonkhanaDatabase db, $UsersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UsersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UsersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UsersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> username = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> passwordHash = const Value.absent(),
                Value<bool> isAdmin = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion(
                id: id,
                username: username,
                name: name,
                passwordHash: passwordHash,
                isAdmin: isAdmin,
                active: active,
                deleted: deleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String username,
                required String name,
                required String passwordHash,
                Value<bool> isAdmin = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UsersCompanion.insert(
                id: id,
                username: username,
                name: name,
                passwordHash: passwordHash,
                isAdmin: isAdmin,
                active: active,
                deleted: deleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UsersTable, User>(table),
                  $$UsersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userPermissionsRefs = false,
                moneyOperationsRefs = false,
                dayClosingsRefs = false,
                stockMovementsRefs = false,
                repairEventsRefs = false,
                userActionsRefs = false,
                phonesRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (userPermissionsRefs) db.userPermissions,
                    if (moneyOperationsRefs) db.moneyOperations,
                    if (dayClosingsRefs) db.dayClosings,
                    if (stockMovementsRefs) db.stockMovements,
                    if (repairEventsRefs) db.repairEvents,
                    if (userActionsRefs) db.userActions,
                    if (phonesRefs) db.phones,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (userPermissionsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          UserPermission,
                          $UserPermissionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._userPermissionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).userPermissionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                      if (moneyOperationsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          MoneyOperation,
                          $MoneyOperationsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._moneyOperationsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).moneyOperationsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                      if (dayClosingsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          DayClosing,
                          $DayClosingsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._dayClosingsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).dayClosingsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                      if (stockMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          StockMovement,
                          $StockMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                      if (repairEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          RepairEventRow,
                          $RepairEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._repairEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).repairEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                      if (userActionsRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          UserActionRow,
                          $UserActionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._userActionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(
                                db,
                                table,
                                p0,
                              ).userActionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                      if (phonesRefs)
                        await $_getPrefetchedDataByColumns<
                          User,
                          $UsersTable,
                          Phone,
                          $PhonesTable
                        >(
                          currentTable: table,
                          referencedTable: $$UsersTableReferences
                              ._phonesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$UsersTableReferences(db, table, p0).phonesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'user_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$UsersTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $UsersTable,
      User,
      $$UsersTableFilterComposer,
      $$UsersTableOrderingComposer,
      $$UsersTableAnnotationComposer,
      $$UsersTableCreateCompanionBuilder,
      $$UsersTableUpdateCompanionBuilder,
      (User, $$UsersTableReferences),
      User,
      PrefetchHooks Function({
        bool userPermissionsRefs,
        bool moneyOperationsRefs,
        bool dayClosingsRefs,
        bool stockMovementsRefs,
        bool repairEventsRefs,
        bool userActionsRefs,
        bool phonesRefs,
      })
    >;
typedef $$UserPermissionsTableCreateCompanionBuilder =
    UserPermissionsCompanion Function({
      required String userId,
      required Permission permission,
      Value<int> rowid,
    });
typedef $$UserPermissionsTableUpdateCompanionBuilder =
    UserPermissionsCompanion Function({
      Value<String> userId,
      Value<Permission> permission,
      Value<int> rowid,
    });

final class $$UserPermissionsTableReferences
    extends
        BaseReferences<
          _$FonkhanaDatabase,
          $UserPermissionsTable,
          UserPermission
        > {
  $$UserPermissionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userIdTable(_$FonkhanaDatabase db) =>
      db.users.createAlias('user_permissions__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserPermissionsTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $UserPermissionsTable> {
  $$UserPermissionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<Permission, Permission, String>
  get permission => $composableBuilder(
    column: $table.permission,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserPermissionsTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $UserPermissionsTable> {
  $$UserPermissionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get permission => $composableBuilder(
    column: $table.permission,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserPermissionsTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $UserPermissionsTable> {
  $$UserPermissionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<Permission, String> get permission =>
      $composableBuilder(
        column: $table.permission,
        builder: (column) => column,
      );

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserPermissionsTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $UserPermissionsTable,
          UserPermission,
          $$UserPermissionsTableFilterComposer,
          $$UserPermissionsTableOrderingComposer,
          $$UserPermissionsTableAnnotationComposer,
          $$UserPermissionsTableCreateCompanionBuilder,
          $$UserPermissionsTableUpdateCompanionBuilder,
          (UserPermission, $$UserPermissionsTableReferences),
          UserPermission,
          PrefetchHooks Function({bool userId})
        > {
  $$UserPermissionsTableTableManager(
    _$FonkhanaDatabase db,
    $UserPermissionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserPermissionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserPermissionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserPermissionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> userId = const Value.absent(),
                Value<Permission> permission = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => UserPermissionsCompanion(
                userId: userId,
                permission: permission,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String userId,
                required Permission permission,
                Value<int> rowid = const Value.absent(),
              }) => UserPermissionsCompanion.insert(
                userId: userId,
                permission: permission,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserPermissionsTable, UserPermission>(table),
                  $$UserPermissionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (userId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.userId,
                        referencedTable: $$UserPermissionsTableReferences
                            ._userIdTable(db),
                        referencedColumn: $$UserPermissionsTableReferences
                            ._userIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UserPermissionsTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $UserPermissionsTable,
      UserPermission,
      $$UserPermissionsTableFilterComposer,
      $$UserPermissionsTableOrderingComposer,
      $$UserPermissionsTableAnnotationComposer,
      $$UserPermissionsTableCreateCompanionBuilder,
      $$UserPermissionsTableUpdateCompanionBuilder,
      (UserPermission, $$UserPermissionsTableReferences),
      UserPermission,
      PrefetchHooks Function({bool userId})
    >;
typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  required String id,
  required AccountKind kind,
  required String name,
  Value<String?> phone,
  Value<bool> active,
  Value<bool> deleted,
  Value<int> rowid,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<String> id,
  Value<AccountKind> kind,
  Value<String> name,
  Value<String?> phone,
  Value<bool> active,
  Value<bool> deleted,
  Value<int> rowid,
});

final class $$AccountsTableReferences
    extends BaseReferences<_$FonkhanaDatabase, $AccountsTable, Account> {
  $$AccountsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MoneyEntriesTable, List<MoneyEntry>>
  _moneyEntriesRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.moneyEntries,
        aliasName: 'accounts__id__money_entries__account_id',
      );

  $$MoneyEntriesTableProcessedTableManager get moneyEntriesRefs {
    final manager = $$MoneyEntriesTableTableManager(
      $_db,
      $_db.moneyEntries,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_moneyEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$DayClosingLinesTable, List<DayClosingLine>>
  _dayClosingLinesRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.dayClosingLines,
        aliasName: 'accounts__id__day_closing_lines__account_id',
      );

  $$DayClosingLinesTableProcessedTableManager get dayClosingLinesRefs {
    final manager = $$DayClosingLinesTableTableManager(
      $_db,
      $_db.dayClosingLines,
    ).filter((f) => f.accountId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _dayClosingLinesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AccountsTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<AccountKind, AccountKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> moneyEntriesRefs(
    Expression<bool> Function($$MoneyEntriesTableFilterComposer f) f,
  ) {
    final $$MoneyEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moneyEntries,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyEntriesTableFilterComposer(
            $db: $db,
            $table: $db.moneyEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> dayClosingLinesRefs(
    Expression<bool> Function($$DayClosingLinesTableFilterComposer f) f,
  ) {
    final $$DayClosingLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayClosingLines,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayClosingLinesTableFilterComposer(
            $db: $db,
            $table: $db.dayClosingLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<AccountKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  Expression<T> moneyEntriesRefs<T extends Object>(
    Expression<T> Function($$MoneyEntriesTableAnnotationComposer a) f,
  ) {
    final $$MoneyEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moneyEntries,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.moneyEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> dayClosingLinesRefs<T extends Object>(
    Expression<T> Function($$DayClosingLinesTableAnnotationComposer a) f,
  ) {
    final $$DayClosingLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayClosingLines,
      getReferencedColumn: (t) => t.accountId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayClosingLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.dayClosingLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AccountsTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $AccountsTable,
          Account,
          $$AccountsTableFilterComposer,
          $$AccountsTableOrderingComposer,
          $$AccountsTableAnnotationComposer,
          $$AccountsTableCreateCompanionBuilder,
          $$AccountsTableUpdateCompanionBuilder,
          (Account, $$AccountsTableReferences),
          Account,
          PrefetchHooks Function({
            bool moneyEntriesRefs,
            bool dayClosingLinesRefs,
          })
        > {
  $$AccountsTableTableManager(_$FonkhanaDatabase db, $AccountsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<AccountKind> kind = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion(
                id: id,
                kind: kind,
                name: name,
                phone: phone,
                active: active,
                deleted: deleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required AccountKind kind,
                required String name,
                Value<String?> phone = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AccountsCompanion.insert(
                id: id,
                kind: kind,
                name: name,
                phone: phone,
                active: active,
                deleted: deleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AccountsTable, Account>(table),
                  $$AccountsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({moneyEntriesRefs = false, dayClosingLinesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (moneyEntriesRefs) db.moneyEntries,
                    if (dayClosingLinesRefs) db.dayClosingLines,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (moneyEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          MoneyEntry,
                          $MoneyEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._moneyEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).moneyEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                      if (dayClosingLinesRefs)
                        await $_getPrefetchedDataByColumns<
                          Account,
                          $AccountsTable,
                          DayClosingLine,
                          $DayClosingLinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AccountsTableReferences
                              ._dayClosingLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AccountsTableReferences(
                                db,
                                table,
                                p0,
                              ).dayClosingLinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'account_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AccountsTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $AccountsTable,
      Account,
      $$AccountsTableFilterComposer,
      $$AccountsTableOrderingComposer,
      $$AccountsTableAnnotationComposer,
      $$AccountsTableCreateCompanionBuilder,
      $$AccountsTableUpdateCompanionBuilder,
      (Account, $$AccountsTableReferences),
      Account,
      PrefetchHooks Function({bool moneyEntriesRefs, bool dayClosingLinesRefs})
    >;
typedef $$CustomersTableCreateCompanionBuilder = CustomersCompanion Function({
  required String id,
  required String name,
  Value<String?> phone,
  Value<bool> deleted,
  Value<int> rowid,
});
typedef $$CustomersTableUpdateCompanionBuilder = CustomersCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> phone,
  Value<bool> deleted,
  Value<int> rowid,
});

final class $$CustomersTableReferences
    extends BaseReferences<_$FonkhanaDatabase, $CustomersTable, Customer> {
  $$CustomersTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MoneyEntriesTable, List<MoneyEntry>>
  _moneyEntriesRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.moneyEntries,
        aliasName: 'customers__id__money_entries__customer_id',
      );

  $$MoneyEntriesTableProcessedTableManager get moneyEntriesRefs {
    final manager = $$MoneyEntriesTableTableManager(
      $_db,
      $_db.moneyEntries,
    ).filter((f) => f.customerId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_moneyEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$CustomersTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $CustomersTable> {
  $$CustomersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> moneyEntriesRefs(
    Expression<bool> Function($$MoneyEntriesTableFilterComposer f) f,
  ) {
    final $$MoneyEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moneyEntries,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyEntriesTableFilterComposer(
            $db: $db,
            $table: $db.moneyEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomersTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $CustomersTable> {
  $$CustomersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CustomersTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $CustomersTable> {
  $$CustomersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  Expression<T> moneyEntriesRefs<T extends Object>(
    Expression<T> Function($$MoneyEntriesTableAnnotationComposer a) f,
  ) {
    final $$MoneyEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moneyEntries,
      getReferencedColumn: (t) => t.customerId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.moneyEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CustomersTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $CustomersTable,
          Customer,
          $$CustomersTableFilterComposer,
          $$CustomersTableOrderingComposer,
          $$CustomersTableAnnotationComposer,
          $$CustomersTableCreateCompanionBuilder,
          $$CustomersTableUpdateCompanionBuilder,
          (Customer, $$CustomersTableReferences),
          Customer,
          PrefetchHooks Function({bool moneyEntriesRefs})
        > {
  $$CustomersTableTableManager(_$FonkhanaDatabase db, $CustomersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CustomersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CustomersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CustomersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion(
                id: id,
                name: name,
                phone: phone,
                deleted: deleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<String?> phone = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CustomersCompanion.insert(
                id: id,
                name: name,
                phone: phone,
                deleted: deleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CustomersTable, Customer>(table),
                  $$CustomersTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({moneyEntriesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (moneyEntriesRefs) db.moneyEntries],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (moneyEntriesRefs)
                    await $_getPrefetchedDataByColumns<
                      Customer,
                      $CustomersTable,
                      MoneyEntry,
                      $MoneyEntriesTable
                    >(
                      currentTable: table,
                      referencedTable: $$CustomersTableReferences
                          ._moneyEntriesRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CustomersTableReferences(
                            db,
                            table,
                            p0,
                          ).moneyEntriesRefs,
                      currentColumn: 'id',
                      referencedColumn: 'customer_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CustomersTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $CustomersTable,
      Customer,
      $$CustomersTableFilterComposer,
      $$CustomersTableOrderingComposer,
      $$CustomersTableAnnotationComposer,
      $$CustomersTableCreateCompanionBuilder,
      $$CustomersTableUpdateCompanionBuilder,
      (Customer, $$CustomersTableReferences),
      Customer,
      PrefetchHooks Function({bool moneyEntriesRefs})
    >;
typedef $$MoneyOperationsTableCreateCompanionBuilder =
    MoneyOperationsCompanion Function({
      required String id,
      required OperationKind kind,
      required int at,
      required String userId,
      Value<String?> note,
      Value<String?> cancels,
      Value<int> rowid,
    });
typedef $$MoneyOperationsTableUpdateCompanionBuilder =
    MoneyOperationsCompanion Function({
      Value<String> id,
      Value<OperationKind> kind,
      Value<int> at,
      Value<String> userId,
      Value<String?> note,
      Value<String?> cancels,
      Value<int> rowid,
    });

final class $$MoneyOperationsTableReferences
    extends
        BaseReferences<
          _$FonkhanaDatabase,
          $MoneyOperationsTable,
          MoneyOperation
        > {
  $$MoneyOperationsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $UsersTable _userIdTable(_$FonkhanaDatabase db) =>
      db.users.createAlias('money_operations__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MoneyOperationsTable _cancelsTable(_$FonkhanaDatabase db) => db
      .moneyOperations
      .createAlias('money_operations__cancels__money_operations__id');

  $$MoneyOperationsTableProcessedTableManager? get cancels {
    final $_column = $_itemColumn<String>('cancels');
    if ($_column == null) return null;
    final manager = $$MoneyOperationsTableTableManager(
      $_db,
      $_db.moneyOperations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cancelsTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$MoneyEntriesTable, List<MoneyEntry>>
  _moneyEntriesRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.moneyEntries,
        aliasName: 'money_operations__id__money_entries__operation_id',
      );

  $$MoneyEntriesTableProcessedTableManager get moneyEntriesRefs {
    final manager = $$MoneyEntriesTableTableManager(
      $_db,
      $_db.moneyEntries,
    ).filter((f) => f.operationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_moneyEntriesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.stockMovements,
        aliasName: 'money_operations__id__stock_movements__operation_id',
      );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.operationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SalesTable, List<SaleRow>> _salesRefsTable(
    _$FonkhanaDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.sales,
    aliasName: 'money_operations__id__sales__id',
  );

  $$SalesTableProcessedTableManager get salesRefs {
    final manager = $$SalesTableTableManager(
      $_db,
      $_db.sales,
    ).filter((f) => f.id.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_salesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RepairPaymentsTable, List<RepairPayment>>
  _repairPaymentsRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.repairPayments,
        aliasName: 'money_operations__id__repair_payments__operation_id',
      );

  $$RepairPaymentsTableProcessedTableManager get repairPaymentsRefs {
    final manager = $$RepairPaymentsTableTableManager(
      $_db,
      $_db.repairPayments,
    ).filter((f) => f.operationId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_repairPaymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MoneyOperationsTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $MoneyOperationsTable> {
  $$MoneyOperationsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<OperationKind, OperationKind, String>
  get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MoneyOperationsTableFilterComposer get cancels {
    final $$MoneyOperationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cancels,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableFilterComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> moneyEntriesRefs(
    Expression<bool> Function($$MoneyEntriesTableFilterComposer f) f,
  ) {
    final $$MoneyEntriesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moneyEntries,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyEntriesTableFilterComposer(
            $db: $db,
            $table: $db.moneyEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> salesRefs(
    Expression<bool> Function($$SalesTableFilterComposer f) f,
  ) {
    final $$SalesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableFilterComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> repairPaymentsRefs(
    Expression<bool> Function($$RepairPaymentsTableFilterComposer f) f,
  ) {
    final $$RepairPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repairPayments,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.repairPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MoneyOperationsTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $MoneyOperationsTable> {
  $$MoneyOperationsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MoneyOperationsTableOrderingComposer get cancels {
    final $$MoneyOperationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cancels,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableOrderingComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MoneyOperationsTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $MoneyOperationsTable> {
  $$MoneyOperationsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<OperationKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MoneyOperationsTableAnnotationComposer get cancels {
    final $$MoneyOperationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cancels,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableAnnotationComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> moneyEntriesRefs<T extends Object>(
    Expression<T> Function($$MoneyEntriesTableAnnotationComposer a) f,
  ) {
    final $$MoneyEntriesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moneyEntries,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyEntriesTableAnnotationComposer(
            $db: $db,
            $table: $db.moneyEntries,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> salesRefs<T extends Object>(
    Expression<T> Function($$SalesTableAnnotationComposer a) f,
  ) {
    final $$SalesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.sales,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SalesTableAnnotationComposer(
            $db: $db,
            $table: $db.sales,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> repairPaymentsRefs<T extends Object>(
    Expression<T> Function($$RepairPaymentsTableAnnotationComposer a) f,
  ) {
    final $$RepairPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repairPayments,
      getReferencedColumn: (t) => t.operationId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.repairPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MoneyOperationsTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $MoneyOperationsTable,
          MoneyOperation,
          $$MoneyOperationsTableFilterComposer,
          $$MoneyOperationsTableOrderingComposer,
          $$MoneyOperationsTableAnnotationComposer,
          $$MoneyOperationsTableCreateCompanionBuilder,
          $$MoneyOperationsTableUpdateCompanionBuilder,
          (MoneyOperation, $$MoneyOperationsTableReferences),
          MoneyOperation,
          PrefetchHooks Function({
            bool userId,
            bool cancels,
            bool moneyEntriesRefs,
            bool stockMovementsRefs,
            bool salesRefs,
            bool repairPaymentsRefs,
          })
        > {
  $$MoneyOperationsTableTableManager(
    _$FonkhanaDatabase db,
    $MoneyOperationsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoneyOperationsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MoneyOperationsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MoneyOperationsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<OperationKind> kind = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<String?> cancels = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoneyOperationsCompanion(
                id: id,
                kind: kind,
                at: at,
                userId: userId,
                note: note,
                cancels: cancels,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required OperationKind kind,
                required int at,
                required String userId,
                Value<String?> note = const Value.absent(),
                Value<String?> cancels = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MoneyOperationsCompanion.insert(
                id: id,
                kind: kind,
                at: at,
                userId: userId,
                note: note,
                cancels: cancels,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MoneyOperationsTable, MoneyOperation>(table),
                  $$MoneyOperationsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                userId = false,
                cancels = false,
                moneyEntriesRefs = false,
                stockMovementsRefs = false,
                salesRefs = false,
                repairPaymentsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (moneyEntriesRefs) db.moneyEntries,
                    if (stockMovementsRefs) db.stockMovements,
                    if (salesRefs) db.sales,
                    if (repairPaymentsRefs) db.repairPayments,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (userId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.userId,
                            referencedTable: $$MoneyOperationsTableReferences
                                ._userIdTable(db),
                            referencedColumn: $$MoneyOperationsTableReferences
                                ._userIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (cancels) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.cancels,
                            referencedTable: $$MoneyOperationsTableReferences
                                ._cancelsTable(db),
                            referencedColumn: $$MoneyOperationsTableReferences
                                ._cancelsTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (moneyEntriesRefs)
                        await $_getPrefetchedDataByColumns<
                          MoneyOperation,
                          $MoneyOperationsTable,
                          MoneyEntry,
                          $MoneyEntriesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MoneyOperationsTableReferences
                              ._moneyEntriesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MoneyOperationsTableReferences(
                                db,
                                table,
                                p0,
                              ).moneyEntriesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'operation_id',
                          typedResults: items,
                        ),
                      if (stockMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          MoneyOperation,
                          $MoneyOperationsTable,
                          StockMovement,
                          $StockMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MoneyOperationsTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MoneyOperationsTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'operation_id',
                          typedResults: items,
                        ),
                      if (salesRefs)
                        await $_getPrefetchedDataByColumns<
                          MoneyOperation,
                          $MoneyOperationsTable,
                          SaleRow,
                          $SalesTable
                        >(
                          currentTable: table,
                          referencedTable: $$MoneyOperationsTableReferences
                              ._salesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MoneyOperationsTableReferences(
                                db,
                                table,
                                p0,
                              ).salesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'id',
                          typedResults: items,
                        ),
                      if (repairPaymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          MoneyOperation,
                          $MoneyOperationsTable,
                          RepairPayment,
                          $RepairPaymentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$MoneyOperationsTableReferences
                              ._repairPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$MoneyOperationsTableReferences(
                                db,
                                table,
                                p0,
                              ).repairPaymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'operation_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$MoneyOperationsTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $MoneyOperationsTable,
      MoneyOperation,
      $$MoneyOperationsTableFilterComposer,
      $$MoneyOperationsTableOrderingComposer,
      $$MoneyOperationsTableAnnotationComposer,
      $$MoneyOperationsTableCreateCompanionBuilder,
      $$MoneyOperationsTableUpdateCompanionBuilder,
      (MoneyOperation, $$MoneyOperationsTableReferences),
      MoneyOperation,
      PrefetchHooks Function({
        bool userId,
        bool cancels,
        bool moneyEntriesRefs,
        bool stockMovementsRefs,
        bool salesRefs,
        bool repairPaymentsRefs,
      })
    >;
typedef $$MoneyEntriesTableCreateCompanionBuilder =
    MoneyEntriesCompanion Function({
      Value<int> id,
      required String operationId,
      required String accountId,
      Value<String?> customerId,
      required int amount,
    });
typedef $$MoneyEntriesTableUpdateCompanionBuilder =
    MoneyEntriesCompanion Function({
      Value<int> id,
      Value<String> operationId,
      Value<String> accountId,
      Value<String?> customerId,
      Value<int> amount,
    });

final class $$MoneyEntriesTableReferences
    extends BaseReferences<_$FonkhanaDatabase, $MoneyEntriesTable, MoneyEntry> {
  $$MoneyEntriesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MoneyOperationsTable _operationIdTable(_$FonkhanaDatabase db) => db
      .moneyOperations
      .createAlias('money_entries__operation_id__money_operations__id');

  $$MoneyOperationsTableProcessedTableManager get operationId {
    final $_column = $_itemColumn<String>('operation_id')!;

    final manager = $$MoneyOperationsTableTableManager(
      $_db,
      $_db.moneyOperations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_operationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccountsTable _accountIdTable(_$FonkhanaDatabase db) =>
      db.accounts.createAlias('money_entries__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $CustomersTable _customerIdTable(_$FonkhanaDatabase db) =>
      db.customers.createAlias('money_entries__customer_id__customers__id');

  $$CustomersTableProcessedTableManager? get customerId {
    final $_column = $_itemColumn<String>('customer_id');
    if ($_column == null) return null;
    final manager = $$CustomersTableTableManager(
      $_db,
      $_db.customers,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_customerIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MoneyEntriesTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $MoneyEntriesTable> {
  $$MoneyEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $$MoneyOperationsTableFilterComposer get operationId {
    final $$MoneyOperationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.operationId,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableFilterComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomersTableFilterComposer get customerId {
    final $$CustomersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableFilterComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MoneyEntriesTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $MoneyEntriesTable> {
  $$MoneyEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $$MoneyOperationsTableOrderingComposer get operationId {
    final $$MoneyOperationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.operationId,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableOrderingComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomersTableOrderingComposer get customerId {
    final $$CustomersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableOrderingComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MoneyEntriesTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $MoneyEntriesTable> {
  $$MoneyEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$MoneyOperationsTableAnnotationComposer get operationId {
    final $$MoneyOperationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.operationId,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableAnnotationComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$CustomersTableAnnotationComposer get customerId {
    final $$CustomersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.customerId,
      referencedTable: $db.customers,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CustomersTableAnnotationComposer(
            $db: $db,
            $table: $db.customers,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MoneyEntriesTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $MoneyEntriesTable,
          MoneyEntry,
          $$MoneyEntriesTableFilterComposer,
          $$MoneyEntriesTableOrderingComposer,
          $$MoneyEntriesTableAnnotationComposer,
          $$MoneyEntriesTableCreateCompanionBuilder,
          $$MoneyEntriesTableUpdateCompanionBuilder,
          (MoneyEntry, $$MoneyEntriesTableReferences),
          MoneyEntry,
          PrefetchHooks Function({
            bool operationId,
            bool accountId,
            bool customerId,
          })
        > {
  $$MoneyEntriesTableTableManager(
    _$FonkhanaDatabase db,
    $MoneyEntriesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MoneyEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MoneyEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MoneyEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<String?> customerId = const Value.absent(),
                Value<int> amount = const Value.absent(),
              }) => MoneyEntriesCompanion(
                id: id,
                operationId: operationId,
                accountId: accountId,
                customerId: customerId,
                amount: amount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String operationId,
                required String accountId,
                Value<String?> customerId = const Value.absent(),
                required int amount,
              }) => MoneyEntriesCompanion.insert(
                id: id,
                operationId: operationId,
                accountId: accountId,
                customerId: customerId,
                amount: amount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MoneyEntriesTable, MoneyEntry>(table),
                  $$MoneyEntriesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({operationId = false, accountId = false, customerId = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (operationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.operationId,
                            referencedTable: $$MoneyEntriesTableReferences
                                ._operationIdTable(db),
                            referencedColumn: $$MoneyEntriesTableReferences
                                ._operationIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (accountId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.accountId,
                            referencedTable: $$MoneyEntriesTableReferences
                                ._accountIdTable(db),
                            referencedColumn: $$MoneyEntriesTableReferences
                                ._accountIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (customerId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.customerId,
                            referencedTable: $$MoneyEntriesTableReferences
                                ._customerIdTable(db),
                            referencedColumn: $$MoneyEntriesTableReferences
                                ._customerIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$MoneyEntriesTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $MoneyEntriesTable,
      MoneyEntry,
      $$MoneyEntriesTableFilterComposer,
      $$MoneyEntriesTableOrderingComposer,
      $$MoneyEntriesTableAnnotationComposer,
      $$MoneyEntriesTableCreateCompanionBuilder,
      $$MoneyEntriesTableUpdateCompanionBuilder,
      (MoneyEntry, $$MoneyEntriesTableReferences),
      MoneyEntry,
      PrefetchHooks Function({
        bool operationId,
        bool accountId,
        bool customerId,
      })
    >;
typedef $$DayClosingsTableCreateCompanionBuilder =
    DayClosingsCompanion Function({
      required String id,
      required int at,
      required String userId,
      required int throughEntry,
      Value<int> rowid,
    });
typedef $$DayClosingsTableUpdateCompanionBuilder =
    DayClosingsCompanion Function({
      Value<String> id,
      Value<int> at,
      Value<String> userId,
      Value<int> throughEntry,
      Value<int> rowid,
    });

final class $$DayClosingsTableReferences
    extends BaseReferences<_$FonkhanaDatabase, $DayClosingsTable, DayClosing> {
  $$DayClosingsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$FonkhanaDatabase db) =>
      db.users.createAlias('day_closings__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$DayClosingLinesTable, List<DayClosingLine>>
  _dayClosingLinesRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.dayClosingLines,
        aliasName: 'day_closings__id__day_closing_lines__closing_id',
      );

  $$DayClosingLinesTableProcessedTableManager get dayClosingLinesRefs {
    final manager = $$DayClosingLinesTableTableManager(
      $_db,
      $_db.dayClosingLines,
    ).filter((f) => f.closingId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _dayClosingLinesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DayClosingsTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $DayClosingsTable> {
  $$DayClosingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get throughEntry => $composableBuilder(
    column: $table.throughEntry,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> dayClosingLinesRefs(
    Expression<bool> Function($$DayClosingLinesTableFilterComposer f) f,
  ) {
    final $$DayClosingLinesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayClosingLines,
      getReferencedColumn: (t) => t.closingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayClosingLinesTableFilterComposer(
            $db: $db,
            $table: $db.dayClosingLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DayClosingsTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $DayClosingsTable> {
  $$DayClosingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get throughEntry => $composableBuilder(
    column: $table.throughEntry,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayClosingsTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $DayClosingsTable> {
  $$DayClosingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<int> get throughEntry => $composableBuilder(
    column: $table.throughEntry,
    builder: (column) => column,
  );

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> dayClosingLinesRefs<T extends Object>(
    Expression<T> Function($$DayClosingLinesTableAnnotationComposer a) f,
  ) {
    final $$DayClosingLinesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.dayClosingLines,
      getReferencedColumn: (t) => t.closingId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayClosingLinesTableAnnotationComposer(
            $db: $db,
            $table: $db.dayClosingLines,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DayClosingsTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $DayClosingsTable,
          DayClosing,
          $$DayClosingsTableFilterComposer,
          $$DayClosingsTableOrderingComposer,
          $$DayClosingsTableAnnotationComposer,
          $$DayClosingsTableCreateCompanionBuilder,
          $$DayClosingsTableUpdateCompanionBuilder,
          (DayClosing, $$DayClosingsTableReferences),
          DayClosing,
          PrefetchHooks Function({bool userId, bool dayClosingLinesRefs})
        > {
  $$DayClosingsTableTableManager(_$FonkhanaDatabase db, $DayClosingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayClosingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayClosingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayClosingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<int> throughEntry = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayClosingsCompanion(
                id: id,
                at: at,
                userId: userId,
                throughEntry: throughEntry,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int at,
                required String userId,
                required int throughEntry,
                Value<int> rowid = const Value.absent(),
              }) => DayClosingsCompanion.insert(
                id: id,
                at: at,
                userId: userId,
                throughEntry: throughEntry,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayClosingsTable, DayClosing>(table),
                  $$DayClosingsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({userId = false, dayClosingLinesRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (dayClosingLinesRefs) db.dayClosingLines,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (userId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.userId,
                            referencedTable: $$DayClosingsTableReferences
                                ._userIdTable(db),
                            referencedColumn: $$DayClosingsTableReferences
                                ._userIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (dayClosingLinesRefs)
                        await $_getPrefetchedDataByColumns<
                          DayClosing,
                          $DayClosingsTable,
                          DayClosingLine,
                          $DayClosingLinesTable
                        >(
                          currentTable: table,
                          referencedTable: $$DayClosingsTableReferences
                              ._dayClosingLinesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DayClosingsTableReferences(
                                db,
                                table,
                                p0,
                              ).dayClosingLinesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'closing_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$DayClosingsTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $DayClosingsTable,
      DayClosing,
      $$DayClosingsTableFilterComposer,
      $$DayClosingsTableOrderingComposer,
      $$DayClosingsTableAnnotationComposer,
      $$DayClosingsTableCreateCompanionBuilder,
      $$DayClosingsTableUpdateCompanionBuilder,
      (DayClosing, $$DayClosingsTableReferences),
      DayClosing,
      PrefetchHooks Function({bool userId, bool dayClosingLinesRefs})
    >;
typedef $$DayClosingLinesTableCreateCompanionBuilder =
    DayClosingLinesCompanion Function({
      required String closingId,
      required String accountId,
      required int opened,
      required int moneyIn,
      required int moneyOut,
      Value<int?> counted,
      Value<int> rowid,
    });
typedef $$DayClosingLinesTableUpdateCompanionBuilder =
    DayClosingLinesCompanion Function({
      Value<String> closingId,
      Value<String> accountId,
      Value<int> opened,
      Value<int> moneyIn,
      Value<int> moneyOut,
      Value<int?> counted,
      Value<int> rowid,
    });

final class $$DayClosingLinesTableReferences
    extends
        BaseReferences<
          _$FonkhanaDatabase,
          $DayClosingLinesTable,
          DayClosingLine
        > {
  $$DayClosingLinesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $DayClosingsTable _closingIdTable(_$FonkhanaDatabase db) => db
      .dayClosings
      .createAlias('day_closing_lines__closing_id__day_closings__id');

  $$DayClosingsTableProcessedTableManager get closingId {
    final $_column = $_itemColumn<String>('closing_id')!;

    final manager = $$DayClosingsTableTableManager(
      $_db,
      $_db.dayClosings,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_closingIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $AccountsTable _accountIdTable(_$FonkhanaDatabase db) =>
      db.accounts.createAlias('day_closing_lines__account_id__accounts__id');

  $$AccountsTableProcessedTableManager get accountId {
    final $_column = $_itemColumn<String>('account_id')!;

    final manager = $$AccountsTableTableManager(
      $_db,
      $_db.accounts,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_accountIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$DayClosingLinesTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $DayClosingLinesTable> {
  $$DayClosingLinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get opened => $composableBuilder(
    column: $table.opened,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get moneyIn => $composableBuilder(
    column: $table.moneyIn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get moneyOut => $composableBuilder(
    column: $table.moneyOut,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get counted => $composableBuilder(
    column: $table.counted,
    builder: (column) => ColumnFilters(column),
  );

  $$DayClosingsTableFilterComposer get closingId {
    final $$DayClosingsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.closingId,
      referencedTable: $db.dayClosings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayClosingsTableFilterComposer(
            $db: $db,
            $table: $db.dayClosings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableFilterComposer get accountId {
    final $$AccountsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableFilterComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayClosingLinesTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $DayClosingLinesTable> {
  $$DayClosingLinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get opened => $composableBuilder(
    column: $table.opened,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moneyIn => $composableBuilder(
    column: $table.moneyIn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get moneyOut => $composableBuilder(
    column: $table.moneyOut,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get counted => $composableBuilder(
    column: $table.counted,
    builder: (column) => ColumnOrderings(column),
  );

  $$DayClosingsTableOrderingComposer get closingId {
    final $$DayClosingsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.closingId,
      referencedTable: $db.dayClosings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayClosingsTableOrderingComposer(
            $db: $db,
            $table: $db.dayClosings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableOrderingComposer get accountId {
    final $$AccountsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableOrderingComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayClosingLinesTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $DayClosingLinesTable> {
  $$DayClosingLinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get opened =>
      $composableBuilder(column: $table.opened, builder: (column) => column);

  GeneratedColumn<int> get moneyIn =>
      $composableBuilder(column: $table.moneyIn, builder: (column) => column);

  GeneratedColumn<int> get moneyOut =>
      $composableBuilder(column: $table.moneyOut, builder: (column) => column);

  GeneratedColumn<int> get counted =>
      $composableBuilder(column: $table.counted, builder: (column) => column);

  $$DayClosingsTableAnnotationComposer get closingId {
    final $$DayClosingsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.closingId,
      referencedTable: $db.dayClosings,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DayClosingsTableAnnotationComposer(
            $db: $db,
            $table: $db.dayClosings,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$AccountsTableAnnotationComposer get accountId {
    final $$AccountsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.accountId,
      referencedTable: $db.accounts,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AccountsTableAnnotationComposer(
            $db: $db,
            $table: $db.accounts,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$DayClosingLinesTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $DayClosingLinesTable,
          DayClosingLine,
          $$DayClosingLinesTableFilterComposer,
          $$DayClosingLinesTableOrderingComposer,
          $$DayClosingLinesTableAnnotationComposer,
          $$DayClosingLinesTableCreateCompanionBuilder,
          $$DayClosingLinesTableUpdateCompanionBuilder,
          (DayClosingLine, $$DayClosingLinesTableReferences),
          DayClosingLine,
          PrefetchHooks Function({bool closingId, bool accountId})
        > {
  $$DayClosingLinesTableTableManager(
    _$FonkhanaDatabase db,
    $DayClosingLinesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DayClosingLinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DayClosingLinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DayClosingLinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> closingId = const Value.absent(),
                Value<String> accountId = const Value.absent(),
                Value<int> opened = const Value.absent(),
                Value<int> moneyIn = const Value.absent(),
                Value<int> moneyOut = const Value.absent(),
                Value<int?> counted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayClosingLinesCompanion(
                closingId: closingId,
                accountId: accountId,
                opened: opened,
                moneyIn: moneyIn,
                moneyOut: moneyOut,
                counted: counted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String closingId,
                required String accountId,
                required int opened,
                required int moneyIn,
                required int moneyOut,
                Value<int?> counted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DayClosingLinesCompanion.insert(
                closingId: closingId,
                accountId: accountId,
                opened: opened,
                moneyIn: moneyIn,
                moneyOut: moneyOut,
                counted: counted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DayClosingLinesTable, DayClosingLine>(table),
                  $$DayClosingLinesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({closingId = false, accountId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (closingId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.closingId,
                        referencedTable: $$DayClosingLinesTableReferences
                            ._closingIdTable(db),
                        referencedColumn: $$DayClosingLinesTableReferences
                            ._closingIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (accountId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.accountId,
                        referencedTable: $$DayClosingLinesTableReferences
                            ._accountIdTable(db),
                        referencedColumn: $$DayClosingLinesTableReferences
                            ._accountIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$DayClosingLinesTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $DayClosingLinesTable,
      DayClosingLine,
      $$DayClosingLinesTableFilterComposer,
      $$DayClosingLinesTableOrderingComposer,
      $$DayClosingLinesTableAnnotationComposer,
      $$DayClosingLinesTableCreateCompanionBuilder,
      $$DayClosingLinesTableUpdateCompanionBuilder,
      (DayClosingLine, $$DayClosingLinesTableReferences),
      DayClosingLine,
      PrefetchHooks Function({bool closingId, bool accountId})
    >;
typedef $$ProductsTableCreateCompanionBuilder = ProductsCompanion Function({
  required String id,
  required ProductSection section,
  required String name,
  Value<bool> used,
  Value<String?> barcode,
  Value<int?> cost,
  required int price,
  Value<bool> active,
  Value<bool> deleted,
  Value<int> rowid,
});
typedef $$ProductsTableUpdateCompanionBuilder = ProductsCompanion Function({
  Value<String> id,
  Value<ProductSection> section,
  Value<String> name,
  Value<bool> used,
  Value<String?> barcode,
  Value<int?> cost,
  Value<int> price,
  Value<bool> active,
  Value<bool> deleted,
  Value<int> rowid,
});

final class $$ProductsTableReferences
    extends BaseReferences<_$FonkhanaDatabase, $ProductsTable, Product> {
  $$ProductsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$ProductPiecesTable, List<ProductPiece>>
  _productPiecesRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.productPieces,
        aliasName: 'products__id__product_pieces__product_id',
      );

  $$ProductPiecesTableProcessedTableManager get productPiecesRefs {
    final manager = $$ProductPiecesTableTableManager(
      $_db,
      $_db.productPieces,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_productPiecesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.stockMovements,
        aliasName: 'products__id__stock_movements__product_id',
      );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SaleItemsTable, List<SaleItem>>
  _saleItemsRefsTable(_$FonkhanaDatabase db) => MultiTypedResultKey.fromTable(
    db.saleItems,
    aliasName: 'products__id__sale_items__product_id',
  );

  $$SaleItemsTableProcessedTableManager get saleItemsRefs {
    final manager = $$SaleItemsTableTableManager(
      $_db,
      $_db.saleItems,
    ).filter((f) => f.productId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_saleItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductsTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $ProductsTable> {
  $$ProductsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<ProductSection, ProductSection, String>
  get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get used => $composableBuilder(
    column: $table.used,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> productPiecesRefs(
    Expression<bool> Function($$ProductPiecesTableFilterComposer f) f,
  ) {
    final $$ProductPiecesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productPieces,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPiecesTableFilterComposer(
            $db: $db,
            $table: $db.productPieces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> saleItemsRefs(
    Expression<bool> Function($$SaleItemsTableFilterComposer f) f,
  ) {
    final $$SaleItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableFilterComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductsTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $ProductsTable> {
  $$ProductsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get used => $composableBuilder(
    column: $table.used,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get active => $composableBuilder(
    column: $table.active,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProductsTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $ProductsTable> {
  $$ProductsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ProductSection, String> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<bool> get used =>
      $composableBuilder(column: $table.used, builder: (column) => column);

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<bool> get active =>
      $composableBuilder(column: $table.active, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  Expression<T> productPiecesRefs<T extends Object>(
    Expression<T> Function($$ProductPiecesTableAnnotationComposer a) f,
  ) {
    final $$ProductPiecesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.productPieces,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPiecesTableAnnotationComposer(
            $db: $db,
            $table: $db.productPieces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> saleItemsRefs<T extends Object>(
    Expression<T> Function($$SaleItemsTableAnnotationComposer a) f,
  ) {
    final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.productId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductsTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $ProductsTable,
          Product,
          $$ProductsTableFilterComposer,
          $$ProductsTableOrderingComposer,
          $$ProductsTableAnnotationComposer,
          $$ProductsTableCreateCompanionBuilder,
          $$ProductsTableUpdateCompanionBuilder,
          (Product, $$ProductsTableReferences),
          Product,
          PrefetchHooks Function({
            bool productPiecesRefs,
            bool stockMovementsRefs,
            bool saleItemsRefs,
          })
        > {
  $$ProductsTableTableManager(_$FonkhanaDatabase db, $ProductsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<ProductSection> section = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<bool> used = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<bool> active = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion(
                id: id,
                section: section,
                name: name,
                used: used,
                barcode: barcode,
                cost: cost,
                price: price,
                active: active,
                deleted: deleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required ProductSection section,
                required String name,
                Value<bool> used = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                required int price,
                Value<bool> active = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductsCompanion.insert(
                id: id,
                section: section,
                name: name,
                used: used,
                barcode: barcode,
                cost: cost,
                price: price,
                active: active,
                deleted: deleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductsTable, Product>(table),
                  $$ProductsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                productPiecesRefs = false,
                stockMovementsRefs = false,
                saleItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (productPiecesRefs) db.productPieces,
                    if (stockMovementsRefs) db.stockMovements,
                    if (saleItemsRefs) db.saleItems,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (productPiecesRefs)
                        await $_getPrefetchedDataByColumns<
                          Product,
                          $ProductsTable,
                          ProductPiece,
                          $ProductPiecesTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._productPiecesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).productPiecesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'product_id',
                          typedResults: items,
                        ),
                      if (stockMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          Product,
                          $ProductsTable,
                          StockMovement,
                          $StockMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'product_id',
                          typedResults: items,
                        ),
                      if (saleItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          Product,
                          $ProductsTable,
                          SaleItem,
                          $SaleItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductsTableReferences
                              ._saleItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductsTableReferences(
                                db,
                                table,
                                p0,
                              ).saleItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'product_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProductsTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $ProductsTable,
      Product,
      $$ProductsTableFilterComposer,
      $$ProductsTableOrderingComposer,
      $$ProductsTableAnnotationComposer,
      $$ProductsTableCreateCompanionBuilder,
      $$ProductsTableUpdateCompanionBuilder,
      (Product, $$ProductsTableReferences),
      Product,
      PrefetchHooks Function({
        bool productPiecesRefs,
        bool stockMovementsRefs,
        bool saleItemsRefs,
      })
    >;
typedef $$ProductPiecesTableCreateCompanionBuilder =
    ProductPiecesCompanion Function({
      required String id,
      required String productId,
      required String serial,
      required int cost,
      Value<int> rowid,
    });
typedef $$ProductPiecesTableUpdateCompanionBuilder =
    ProductPiecesCompanion Function({
      Value<String> id,
      Value<String> productId,
      Value<String> serial,
      Value<int> cost,
      Value<int> rowid,
    });

final class $$ProductPiecesTableReferences
    extends
        BaseReferences<_$FonkhanaDatabase, $ProductPiecesTable, ProductPiece> {
  $$ProductPiecesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductsTable _productIdTable(_$FonkhanaDatabase db) =>
      db.products.createAlias('product_pieces__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StockMovementsTable, List<StockMovement>>
  _stockMovementsRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.stockMovements,
        aliasName: 'product_pieces__id__stock_movements__piece_id',
      );

  $$StockMovementsTableProcessedTableManager get stockMovementsRefs {
    final manager = $$StockMovementsTableTableManager(
      $_db,
      $_db.stockMovements,
    ).filter((f) => f.pieceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_stockMovementsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SaleItemsTable, List<SaleItem>>
  _saleItemsRefsTable(_$FonkhanaDatabase db) => MultiTypedResultKey.fromTable(
    db.saleItems,
    aliasName: 'product_pieces__id__sale_items__piece_id',
  );

  $$SaleItemsTableProcessedTableManager get saleItemsRefs {
    final manager = $$SaleItemsTableTableManager(
      $_db,
      $_db.saleItems,
    ).filter((f) => f.pieceId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_saleItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ProductPiecesTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $ProductPiecesTable> {
  $$ProductPiecesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> stockMovementsRefs(
    Expression<bool> Function($$StockMovementsTableFilterComposer f) f,
  ) {
    final $$StockMovementsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.pieceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableFilterComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> saleItemsRefs(
    Expression<bool> Function($$SaleItemsTableFilterComposer f) f,
  ) {
    final $$SaleItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.pieceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableFilterComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductPiecesTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $ProductPiecesTable> {
  $$ProductPiecesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get serial => $composableBuilder(
    column: $table.serial,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ProductPiecesTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $ProductPiecesTable> {
  $$ProductPiecesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get serial =>
      $composableBuilder(column: $table.serial, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> stockMovementsRefs<T extends Object>(
    Expression<T> Function($$StockMovementsTableAnnotationComposer a) f,
  ) {
    final $$StockMovementsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stockMovements,
      getReferencedColumn: (t) => t.pieceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StockMovementsTableAnnotationComposer(
            $db: $db,
            $table: $db.stockMovements,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> saleItemsRefs<T extends Object>(
    Expression<T> Function($$SaleItemsTableAnnotationComposer a) f,
  ) {
    final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.pieceId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ProductPiecesTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $ProductPiecesTable,
          ProductPiece,
          $$ProductPiecesTableFilterComposer,
          $$ProductPiecesTableOrderingComposer,
          $$ProductPiecesTableAnnotationComposer,
          $$ProductPiecesTableCreateCompanionBuilder,
          $$ProductPiecesTableUpdateCompanionBuilder,
          (ProductPiece, $$ProductPiecesTableReferences),
          ProductPiece,
          PrefetchHooks Function({
            bool productId,
            bool stockMovementsRefs,
            bool saleItemsRefs,
          })
        > {
  $$ProductPiecesTableTableManager(
    _$FonkhanaDatabase db,
    $ProductPiecesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProductPiecesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProductPiecesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProductPiecesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String> serial = const Value.absent(),
                Value<int> cost = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProductPiecesCompanion(
                id: id,
                productId: productId,
                serial: serial,
                cost: cost,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String productId,
                required String serial,
                required int cost,
                Value<int> rowid = const Value.absent(),
              }) => ProductPiecesCompanion.insert(
                id: id,
                productId: productId,
                serial: serial,
                cost: cost,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProductPiecesTable, ProductPiece>(table),
                  $$ProductPiecesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                productId = false,
                stockMovementsRefs = false,
                saleItemsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (stockMovementsRefs) db.stockMovements,
                    if (saleItemsRefs) db.saleItems,
                  ],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (productId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.productId,
                            referencedTable: $$ProductPiecesTableReferences
                                ._productIdTable(db),
                            referencedColumn: $$ProductPiecesTableReferences
                                ._productIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (stockMovementsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductPiece,
                          $ProductPiecesTable,
                          StockMovement,
                          $StockMovementsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductPiecesTableReferences
                              ._stockMovementsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductPiecesTableReferences(
                                db,
                                table,
                                p0,
                              ).stockMovementsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'piece_id',
                          typedResults: items,
                        ),
                      if (saleItemsRefs)
                        await $_getPrefetchedDataByColumns<
                          ProductPiece,
                          $ProductPiecesTable,
                          SaleItem,
                          $SaleItemsTable
                        >(
                          currentTable: table,
                          referencedTable: $$ProductPiecesTableReferences
                              ._saleItemsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ProductPiecesTableReferences(
                                db,
                                table,
                                p0,
                              ).saleItemsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'piece_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$ProductPiecesTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $ProductPiecesTable,
      ProductPiece,
      $$ProductPiecesTableFilterComposer,
      $$ProductPiecesTableOrderingComposer,
      $$ProductPiecesTableAnnotationComposer,
      $$ProductPiecesTableCreateCompanionBuilder,
      $$ProductPiecesTableUpdateCompanionBuilder,
      (ProductPiece, $$ProductPiecesTableReferences),
      ProductPiece,
      PrefetchHooks Function({
        bool productId,
        bool stockMovementsRefs,
        bool saleItemsRefs,
      })
    >;
typedef $$StockMovementsTableCreateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<int> id,
      required String productId,
      Value<String?> pieceId,
      required int quantity,
      required StockReason reason,
      Value<String?> operationId,
      required int at,
      required String userId,
      Value<String?> note,
      Value<int?> cost,
      Value<int?> costBefore,
    });
typedef $$StockMovementsTableUpdateCompanionBuilder =
    StockMovementsCompanion Function({
      Value<int> id,
      Value<String> productId,
      Value<String?> pieceId,
      Value<int> quantity,
      Value<StockReason> reason,
      Value<String?> operationId,
      Value<int> at,
      Value<String> userId,
      Value<String?> note,
      Value<int?> cost,
      Value<int?> costBefore,
    });

final class $$StockMovementsTableReferences
    extends
        BaseReferences<
          _$FonkhanaDatabase,
          $StockMovementsTable,
          StockMovement
        > {
  $$StockMovementsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ProductsTable _productIdTable(_$FonkhanaDatabase db) =>
      db.products.createAlias('stock_movements__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductPiecesTable _pieceIdTable(_$FonkhanaDatabase db) => db
      .productPieces
      .createAlias('stock_movements__piece_id__product_pieces__id');

  $$ProductPiecesTableProcessedTableManager? get pieceId {
    final $_column = $_itemColumn<String>('piece_id');
    if ($_column == null) return null;
    final manager = $$ProductPiecesTableTableManager(
      $_db,
      $_db.productPieces,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pieceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $MoneyOperationsTable _operationIdTable(_$FonkhanaDatabase db) => db
      .moneyOperations
      .createAlias('stock_movements__operation_id__money_operations__id');

  $$MoneyOperationsTableProcessedTableManager? get operationId {
    final $_column = $_itemColumn<String>('operation_id');
    if ($_column == null) return null;
    final manager = $$MoneyOperationsTableTableManager(
      $_db,
      $_db.moneyOperations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_operationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $UsersTable _userIdTable(_$FonkhanaDatabase db) =>
      db.users.createAlias('stock_movements__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StockMovementsTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $StockMovementsTable> {
  $$StockMovementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StockReason, StockReason, String> get reason =>
      $composableBuilder(
        column: $table.reason,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get costBefore => $composableBuilder(
    column: $table.costBefore,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductPiecesTableFilterComposer get pieceId {
    final $$ProductPiecesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pieceId,
      referencedTable: $db.productPieces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPiecesTableFilterComposer(
            $db: $db,
            $table: $db.productPieces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MoneyOperationsTableFilterComposer get operationId {
    final $$MoneyOperationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.operationId,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableFilterComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $StockMovementsTable> {
  $$StockMovementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get costBefore => $composableBuilder(
    column: $table.costBefore,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductPiecesTableOrderingComposer get pieceId {
    final $$ProductPiecesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pieceId,
      referencedTable: $db.productPieces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPiecesTableOrderingComposer(
            $db: $db,
            $table: $db.productPieces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MoneyOperationsTableOrderingComposer get operationId {
    final $$MoneyOperationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.operationId,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableOrderingComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $StockMovementsTable> {
  $$StockMovementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StockReason, String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumn<int> get costBefore => $composableBuilder(
    column: $table.costBefore,
    builder: (column) => column,
  );

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductPiecesTableAnnotationComposer get pieceId {
    final $$ProductPiecesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pieceId,
      referencedTable: $db.productPieces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPiecesTableAnnotationComposer(
            $db: $db,
            $table: $db.productPieces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$MoneyOperationsTableAnnotationComposer get operationId {
    final $$MoneyOperationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.operationId,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableAnnotationComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StockMovementsTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $StockMovementsTable,
          StockMovement,
          $$StockMovementsTableFilterComposer,
          $$StockMovementsTableOrderingComposer,
          $$StockMovementsTableAnnotationComposer,
          $$StockMovementsTableCreateCompanionBuilder,
          $$StockMovementsTableUpdateCompanionBuilder,
          (StockMovement, $$StockMovementsTableReferences),
          StockMovement,
          PrefetchHooks Function({
            bool productId,
            bool pieceId,
            bool operationId,
            bool userId,
          })
        > {
  $$StockMovementsTableTableManager(
    _$FonkhanaDatabase db,
    $StockMovementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StockMovementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StockMovementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StockMovementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String?> pieceId = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<StockReason> reason = const Value.absent(),
                Value<String?> operationId = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                Value<int?> costBefore = const Value.absent(),
              }) => StockMovementsCompanion(
                id: id,
                productId: productId,
                pieceId: pieceId,
                quantity: quantity,
                reason: reason,
                operationId: operationId,
                at: at,
                userId: userId,
                note: note,
                cost: cost,
                costBefore: costBefore,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String productId,
                Value<String?> pieceId = const Value.absent(),
                required int quantity,
                required StockReason reason,
                Value<String?> operationId = const Value.absent(),
                required int at,
                required String userId,
                Value<String?> note = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                Value<int?> costBefore = const Value.absent(),
              }) => StockMovementsCompanion.insert(
                id: id,
                productId: productId,
                pieceId: pieceId,
                quantity: quantity,
                reason: reason,
                operationId: operationId,
                at: at,
                userId: userId,
                note: note,
                cost: cost,
                costBefore: costBefore,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StockMovementsTable, StockMovement>(table),
                  $$StockMovementsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                productId = false,
                pieceId = false,
                operationId = false,
                userId = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (productId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.productId,
                            referencedTable: $$StockMovementsTableReferences
                                ._productIdTable(db),
                            referencedColumn: $$StockMovementsTableReferences
                                ._productIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (pieceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pieceId,
                            referencedTable: $$StockMovementsTableReferences
                                ._pieceIdTable(db),
                            referencedColumn: $$StockMovementsTableReferences
                                ._pieceIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (operationId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.operationId,
                            referencedTable: $$StockMovementsTableReferences
                                ._operationIdTable(db),
                            referencedColumn: $$StockMovementsTableReferences
                                ._operationIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (userId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.userId,
                            referencedTable: $$StockMovementsTableReferences
                                ._userIdTable(db),
                            referencedColumn: $$StockMovementsTableReferences
                                ._userIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$StockMovementsTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $StockMovementsTable,
      StockMovement,
      $$StockMovementsTableFilterComposer,
      $$StockMovementsTableOrderingComposer,
      $$StockMovementsTableAnnotationComposer,
      $$StockMovementsTableCreateCompanionBuilder,
      $$StockMovementsTableUpdateCompanionBuilder,
      (StockMovement, $$StockMovementsTableReferences),
      StockMovement,
      PrefetchHooks Function({
        bool productId,
        bool pieceId,
        bool operationId,
        bool userId,
      })
    >;
typedef $$SalesTableCreateCompanionBuilder = SalesCompanion Function({
  required String id,
  Value<int?> number,
  Value<String?> returns,
  Value<int> rowid,
});
typedef $$SalesTableUpdateCompanionBuilder = SalesCompanion Function({
  Value<String> id,
  Value<int?> number,
  Value<String?> returns,
  Value<int> rowid,
});

final class $$SalesTableReferences
    extends BaseReferences<_$FonkhanaDatabase, $SalesTable, SaleRow> {
  $$SalesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MoneyOperationsTable _idTable(_$FonkhanaDatabase db) =>
      db.moneyOperations.createAlias('sales__id__money_operations__id');

  $$MoneyOperationsTableProcessedTableManager get id {
    final $_column = $_itemColumn<String>('id')!;

    final manager = $$MoneyOperationsTableTableManager(
      $_db,
      $_db.moneyOperations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_idTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SalesTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $SalesTable> {
  $$SalesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  $$MoneyOperationsTableFilterComposer get id {
    final $$MoneyOperationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableFilterComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SalesTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $SalesTable> {
  $$SalesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  $$MoneyOperationsTableOrderingComposer get id {
    final $$MoneyOperationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableOrderingComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SalesTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $SalesTable> {
  $$SalesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  $$MoneyOperationsTableAnnotationComposer get id {
    final $$MoneyOperationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableAnnotationComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SalesTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $SalesTable,
          SaleRow,
          $$SalesTableFilterComposer,
          $$SalesTableOrderingComposer,
          $$SalesTableAnnotationComposer,
          $$SalesTableCreateCompanionBuilder,
          $$SalesTableUpdateCompanionBuilder,
          (SaleRow, $$SalesTableReferences),
          SaleRow,
          PrefetchHooks Function({bool id})
        > {
  $$SalesTableTableManager(_$FonkhanaDatabase db, $SalesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SalesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SalesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SalesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> number = const Value.absent(),
                Value<String?> returns = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SalesCompanion(
                id: id,
                number: number,
                returns: returns,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> number = const Value.absent(),
                Value<String?> returns = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SalesCompanion.insert(
                id: id,
                number: number,
                returns: returns,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SalesTable, SaleRow>(table),
                  $$SalesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({id = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (id) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.id,
                        referencedTable: $$SalesTableReferences._idTable(db),
                        referencedColumn: $$SalesTableReferences
                            ._idTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SalesTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $SalesTable,
      SaleRow,
      $$SalesTableFilterComposer,
      $$SalesTableOrderingComposer,
      $$SalesTableAnnotationComposer,
      $$SalesTableCreateCompanionBuilder,
      $$SalesTableUpdateCompanionBuilder,
      (SaleRow, $$SalesTableReferences),
      SaleRow,
      PrefetchHooks Function({bool id})
    >;
typedef $$SaleItemsTableCreateCompanionBuilder = SaleItemsCompanion Function({
  Value<int> id,
  required String saleId,
  required String productId,
  Value<String?> pieceId,
  required String name,
  required int quantity,
  required int price,
  Value<int?> cost,
  Value<int?> returnsItem,
});
typedef $$SaleItemsTableUpdateCompanionBuilder = SaleItemsCompanion Function({
  Value<int> id,
  Value<String> saleId,
  Value<String> productId,
  Value<String?> pieceId,
  Value<String> name,
  Value<int> quantity,
  Value<int> price,
  Value<int?> cost,
  Value<int?> returnsItem,
});

final class $$SaleItemsTableReferences
    extends BaseReferences<_$FonkhanaDatabase, $SaleItemsTable, SaleItem> {
  $$SaleItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $ProductsTable _productIdTable(_$FonkhanaDatabase db) =>
      db.products.createAlias('sale_items__product_id__products__id');

  $$ProductsTableProcessedTableManager get productId {
    final $_column = $_itemColumn<String>('product_id')!;

    final manager = $$ProductsTableTableManager(
      $_db,
      $_db.products,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_productIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $ProductPiecesTable _pieceIdTable(_$FonkhanaDatabase db) =>
      db.productPieces.createAlias('sale_items__piece_id__product_pieces__id');

  $$ProductPiecesTableProcessedTableManager? get pieceId {
    final $_column = $_itemColumn<String>('piece_id');
    if ($_column == null) return null;
    final manager = $$ProductPiecesTableTableManager(
      $_db,
      $_db.productPieces,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_pieceIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $SaleItemsTable _returnsItemTable(_$FonkhanaDatabase db) =>
      db.saleItems.createAlias('sale_items__returns_item__sale_items__id');

  $$SaleItemsTableProcessedTableManager? get returnsItem {
    final $_column = $_itemColumn<int>('returns_item');
    if ($_column == null) return null;
    final manager = $$SaleItemsTableTableManager(
      $_db,
      $_db.saleItems,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_returnsItemTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SaleItemsTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $SaleItemsTable> {
  $$SaleItemsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  $$ProductsTableFilterComposer get productId {
    final $$ProductsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableFilterComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductPiecesTableFilterComposer get pieceId {
    final $$ProductPiecesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pieceId,
      referencedTable: $db.productPieces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPiecesTableFilterComposer(
            $db: $db,
            $table: $db.productPieces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SaleItemsTableFilterComposer get returnsItem {
    final $$SaleItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.returnsItem,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableFilterComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleItemsTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $SaleItemsTable> {
  $$SaleItemsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get price => $composableBuilder(
    column: $table.price,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  $$ProductsTableOrderingComposer get productId {
    final $$ProductsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableOrderingComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductPiecesTableOrderingComposer get pieceId {
    final $$ProductPiecesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pieceId,
      referencedTable: $db.productPieces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPiecesTableOrderingComposer(
            $db: $db,
            $table: $db.productPieces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SaleItemsTableOrderingComposer get returnsItem {
    final $$SaleItemsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.returnsItem,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableOrderingComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleItemsTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $SaleItemsTable> {
  $$SaleItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<int> get price =>
      $composableBuilder(column: $table.price, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  $$ProductsTableAnnotationComposer get productId {
    final $$ProductsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.productId,
      referencedTable: $db.products,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductsTableAnnotationComposer(
            $db: $db,
            $table: $db.products,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$ProductPiecesTableAnnotationComposer get pieceId {
    final $$ProductPiecesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.pieceId,
      referencedTable: $db.productPieces,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ProductPiecesTableAnnotationComposer(
            $db: $db,
            $table: $db.productPieces,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$SaleItemsTableAnnotationComposer get returnsItem {
    final $$SaleItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.returnsItem,
      referencedTable: $db.saleItems,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SaleItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.saleItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SaleItemsTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $SaleItemsTable,
          SaleItem,
          $$SaleItemsTableFilterComposer,
          $$SaleItemsTableOrderingComposer,
          $$SaleItemsTableAnnotationComposer,
          $$SaleItemsTableCreateCompanionBuilder,
          $$SaleItemsTableUpdateCompanionBuilder,
          (SaleItem, $$SaleItemsTableReferences),
          SaleItem,
          PrefetchHooks Function({
            bool productId,
            bool pieceId,
            bool returnsItem,
          })
        > {
  $$SaleItemsTableTableManager(_$FonkhanaDatabase db, $SaleItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SaleItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SaleItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SaleItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> saleId = const Value.absent(),
                Value<String> productId = const Value.absent(),
                Value<String?> pieceId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> quantity = const Value.absent(),
                Value<int> price = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                Value<int?> returnsItem = const Value.absent(),
              }) => SaleItemsCompanion(
                id: id,
                saleId: saleId,
                productId: productId,
                pieceId: pieceId,
                name: name,
                quantity: quantity,
                price: price,
                cost: cost,
                returnsItem: returnsItem,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String saleId,
                required String productId,
                Value<String?> pieceId = const Value.absent(),
                required String name,
                required int quantity,
                required int price,
                Value<int?> cost = const Value.absent(),
                Value<int?> returnsItem = const Value.absent(),
              }) => SaleItemsCompanion.insert(
                id: id,
                saleId: saleId,
                productId: productId,
                pieceId: pieceId,
                name: name,
                quantity: quantity,
                price: price,
                cost: cost,
                returnsItem: returnsItem,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SaleItemsTable, SaleItem>(table),
                  $$SaleItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({productId = false, pieceId = false, returnsItem = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [],
                  addJoins:
                      <
                        T extends TableManagerState<
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic,
                          dynamic
                        >
                      >(state) {
                        if (productId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.productId,
                            referencedTable: $$SaleItemsTableReferences
                                ._productIdTable(db),
                            referencedColumn: $$SaleItemsTableReferences
                                ._productIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (pieceId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.pieceId,
                            referencedTable: $$SaleItemsTableReferences
                                ._pieceIdTable(db),
                            referencedColumn: $$SaleItemsTableReferences
                                ._pieceIdTable(db)
                                .id,
                          ) as T;
                        }
                        if (returnsItem) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.returnsItem,
                            referencedTable: $$SaleItemsTableReferences
                                ._returnsItemTable(db),
                            referencedColumn: $$SaleItemsTableReferences
                                ._returnsItemTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [];
                  },
                );
              },
        ),
      );
}

typedef $$SaleItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $SaleItemsTable,
      SaleItem,
      $$SaleItemsTableFilterComposer,
      $$SaleItemsTableOrderingComposer,
      $$SaleItemsTableAnnotationComposer,
      $$SaleItemsTableCreateCompanionBuilder,
      $$SaleItemsTableUpdateCompanionBuilder,
      (SaleItem, $$SaleItemsTableReferences),
      SaleItem,
      PrefetchHooks Function({bool productId, bool pieceId, bool returnsItem})
    >;
typedef $$RepairsTableCreateCompanionBuilder = RepairsCompanion Function({
  required String id,
  required int number,
  required String customer,
  Value<String?> phone,
  required String device,
  required String fault,
  Value<int?> cost,
  required RepairStatus status,
  Value<bool> deleted,
  Value<int> rowid,
});
typedef $$RepairsTableUpdateCompanionBuilder = RepairsCompanion Function({
  Value<String> id,
  Value<int> number,
  Value<String> customer,
  Value<String?> phone,
  Value<String> device,
  Value<String> fault,
  Value<int?> cost,
  Value<RepairStatus> status,
  Value<bool> deleted,
  Value<int> rowid,
});

final class $$RepairsTableReferences
    extends BaseReferences<_$FonkhanaDatabase, $RepairsTable, RepairRow> {
  $$RepairsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RepairPaymentsTable, List<RepairPayment>>
  _repairPaymentsRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.repairPayments,
        aliasName: 'repairs__id__repair_payments__repair_id',
      );

  $$RepairPaymentsTableProcessedTableManager get repairPaymentsRefs {
    final manager = $$RepairPaymentsTableTableManager(
      $_db,
      $_db.repairPayments,
    ).filter((f) => f.repairId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_repairPaymentsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RepairEventsTable, List<RepairEventRow>>
  _repairEventsRefsTable(_$FonkhanaDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.repairEvents,
        aliasName: 'repairs__id__repair_events__repair_id',
      );

  $$RepairEventsTableProcessedTableManager get repairEventsRefs {
    final manager = $$RepairEventsTableTableManager(
      $_db,
      $_db.repairEvents,
    ).filter((f) => f.repairId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_repairEventsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$RepairsTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $RepairsTable> {
  $$RepairsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customer => $composableBuilder(
    column: $table.customer,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fault => $composableBuilder(
    column: $table.fault,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RepairStatus, RepairStatus, String>
  get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> repairPaymentsRefs(
    Expression<bool> Function($$RepairPaymentsTableFilterComposer f) f,
  ) {
    final $$RepairPaymentsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repairPayments,
      getReferencedColumn: (t) => t.repairId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairPaymentsTableFilterComposer(
            $db: $db,
            $table: $db.repairPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> repairEventsRefs(
    Expression<bool> Function($$RepairEventsTableFilterComposer f) f,
  ) {
    final $$RepairEventsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repairEvents,
      getReferencedColumn: (t) => t.repairId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairEventsTableFilterComposer(
            $db: $db,
            $table: $db.repairEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RepairsTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $RepairsTable> {
  $$RepairsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get number => $composableBuilder(
    column: $table.number,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customer => $composableBuilder(
    column: $table.customer,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phone => $composableBuilder(
    column: $table.phone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get device => $composableBuilder(
    column: $table.device,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fault => $composableBuilder(
    column: $table.fault,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get deleted => $composableBuilder(
    column: $table.deleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RepairsTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $RepairsTable> {
  $$RepairsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get number =>
      $composableBuilder(column: $table.number, builder: (column) => column);

  GeneratedColumn<String> get customer =>
      $composableBuilder(column: $table.customer, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get device =>
      $composableBuilder(column: $table.device, builder: (column) => column);

  GeneratedColumn<String> get fault =>
      $composableBuilder(column: $table.fault, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RepairStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<bool> get deleted =>
      $composableBuilder(column: $table.deleted, builder: (column) => column);

  Expression<T> repairPaymentsRefs<T extends Object>(
    Expression<T> Function($$RepairPaymentsTableAnnotationComposer a) f,
  ) {
    final $$RepairPaymentsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repairPayments,
      getReferencedColumn: (t) => t.repairId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairPaymentsTableAnnotationComposer(
            $db: $db,
            $table: $db.repairPayments,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> repairEventsRefs<T extends Object>(
    Expression<T> Function($$RepairEventsTableAnnotationComposer a) f,
  ) {
    final $$RepairEventsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.repairEvents,
      getReferencedColumn: (t) => t.repairId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairEventsTableAnnotationComposer(
            $db: $db,
            $table: $db.repairEvents,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$RepairsTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $RepairsTable,
          RepairRow,
          $$RepairsTableFilterComposer,
          $$RepairsTableOrderingComposer,
          $$RepairsTableAnnotationComposer,
          $$RepairsTableCreateCompanionBuilder,
          $$RepairsTableUpdateCompanionBuilder,
          (RepairRow, $$RepairsTableReferences),
          RepairRow,
          PrefetchHooks Function({
            bool repairPaymentsRefs,
            bool repairEventsRefs,
          })
        > {
  $$RepairsTableTableManager(_$FonkhanaDatabase db, $RepairsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepairsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepairsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepairsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> number = const Value.absent(),
                Value<String> customer = const Value.absent(),
                Value<String?> phone = const Value.absent(),
                Value<String> device = const Value.absent(),
                Value<String> fault = const Value.absent(),
                Value<int?> cost = const Value.absent(),
                Value<RepairStatus> status = const Value.absent(),
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RepairsCompanion(
                id: id,
                number: number,
                customer: customer,
                phone: phone,
                device: device,
                fault: fault,
                cost: cost,
                status: status,
                deleted: deleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int number,
                required String customer,
                Value<String?> phone = const Value.absent(),
                required String device,
                required String fault,
                Value<int?> cost = const Value.absent(),
                required RepairStatus status,
                Value<bool> deleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RepairsCompanion.insert(
                id: id,
                number: number,
                customer: customer,
                phone: phone,
                device: device,
                fault: fault,
                cost: cost,
                status: status,
                deleted: deleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RepairsTable, RepairRow>(table),
                  $$RepairsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({repairPaymentsRefs = false, repairEventsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (repairPaymentsRefs) db.repairPayments,
                    if (repairEventsRefs) db.repairEvents,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (repairPaymentsRefs)
                        await $_getPrefetchedDataByColumns<
                          RepairRow,
                          $RepairsTable,
                          RepairPayment,
                          $RepairPaymentsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RepairsTableReferences
                              ._repairPaymentsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RepairsTableReferences(
                                db,
                                table,
                                p0,
                              ).repairPaymentsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'repair_id',
                          typedResults: items,
                        ),
                      if (repairEventsRefs)
                        await $_getPrefetchedDataByColumns<
                          RepairRow,
                          $RepairsTable,
                          RepairEventRow,
                          $RepairEventsTable
                        >(
                          currentTable: table,
                          referencedTable: $$RepairsTableReferences
                              ._repairEventsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$RepairsTableReferences(
                                db,
                                table,
                                p0,
                              ).repairEventsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'repair_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$RepairsTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $RepairsTable,
      RepairRow,
      $$RepairsTableFilterComposer,
      $$RepairsTableOrderingComposer,
      $$RepairsTableAnnotationComposer,
      $$RepairsTableCreateCompanionBuilder,
      $$RepairsTableUpdateCompanionBuilder,
      (RepairRow, $$RepairsTableReferences),
      RepairRow,
      PrefetchHooks Function({bool repairPaymentsRefs, bool repairEventsRefs})
    >;
typedef $$RepairPaymentsTableCreateCompanionBuilder =
    RepairPaymentsCompanion Function({
      required String operationId,
      required String repairId,
      Value<int> rowid,
    });
typedef $$RepairPaymentsTableUpdateCompanionBuilder =
    RepairPaymentsCompanion Function({
      Value<String> operationId,
      Value<String> repairId,
      Value<int> rowid,
    });

final class $$RepairPaymentsTableReferences
    extends
        BaseReferences<
          _$FonkhanaDatabase,
          $RepairPaymentsTable,
          RepairPayment
        > {
  $$RepairPaymentsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $MoneyOperationsTable _operationIdTable(_$FonkhanaDatabase db) => db
      .moneyOperations
      .createAlias('repair_payments__operation_id__money_operations__id');

  $$MoneyOperationsTableProcessedTableManager get operationId {
    final $_column = $_itemColumn<String>('operation_id')!;

    final manager = $$MoneyOperationsTableTableManager(
      $_db,
      $_db.moneyOperations,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_operationIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $RepairsTable _repairIdTable(_$FonkhanaDatabase db) =>
      db.repairs.createAlias('repair_payments__repair_id__repairs__id');

  $$RepairsTableProcessedTableManager get repairId {
    final $_column = $_itemColumn<String>('repair_id')!;

    final manager = $$RepairsTableTableManager(
      $_db,
      $_db.repairs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_repairIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RepairPaymentsTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $RepairPaymentsTable> {
  $$RepairPaymentsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MoneyOperationsTableFilterComposer get operationId {
    final $$MoneyOperationsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.operationId,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableFilterComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RepairsTableFilterComposer get repairId {
    final $$RepairsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repairId,
      referencedTable: $db.repairs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairsTableFilterComposer(
            $db: $db,
            $table: $db.repairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepairPaymentsTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $RepairPaymentsTable> {
  $$RepairPaymentsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MoneyOperationsTableOrderingComposer get operationId {
    final $$MoneyOperationsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.operationId,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableOrderingComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RepairsTableOrderingComposer get repairId {
    final $$RepairsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repairId,
      referencedTable: $db.repairs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairsTableOrderingComposer(
            $db: $db,
            $table: $db.repairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepairPaymentsTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $RepairPaymentsTable> {
  $$RepairPaymentsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$MoneyOperationsTableAnnotationComposer get operationId {
    final $$MoneyOperationsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.operationId,
      referencedTable: $db.moneyOperations,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MoneyOperationsTableAnnotationComposer(
            $db: $db,
            $table: $db.moneyOperations,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$RepairsTableAnnotationComposer get repairId {
    final $$RepairsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repairId,
      referencedTable: $db.repairs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairsTableAnnotationComposer(
            $db: $db,
            $table: $db.repairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepairPaymentsTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $RepairPaymentsTable,
          RepairPayment,
          $$RepairPaymentsTableFilterComposer,
          $$RepairPaymentsTableOrderingComposer,
          $$RepairPaymentsTableAnnotationComposer,
          $$RepairPaymentsTableCreateCompanionBuilder,
          $$RepairPaymentsTableUpdateCompanionBuilder,
          (RepairPayment, $$RepairPaymentsTableReferences),
          RepairPayment,
          PrefetchHooks Function({bool operationId, bool repairId})
        > {
  $$RepairPaymentsTableTableManager(
    _$FonkhanaDatabase db,
    $RepairPaymentsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepairPaymentsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepairPaymentsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepairPaymentsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> operationId = const Value.absent(),
                Value<String> repairId = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RepairPaymentsCompanion(
                operationId: operationId,
                repairId: repairId,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String operationId,
                required String repairId,
                Value<int> rowid = const Value.absent(),
              }) => RepairPaymentsCompanion.insert(
                operationId: operationId,
                repairId: repairId,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RepairPaymentsTable, RepairPayment>(table),
                  $$RepairPaymentsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({operationId = false, repairId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (operationId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.operationId,
                        referencedTable: $$RepairPaymentsTableReferences
                            ._operationIdTable(db),
                        referencedColumn: $$RepairPaymentsTableReferences
                            ._operationIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (repairId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.repairId,
                        referencedTable: $$RepairPaymentsTableReferences
                            ._repairIdTable(db),
                        referencedColumn: $$RepairPaymentsTableReferences
                            ._repairIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RepairPaymentsTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $RepairPaymentsTable,
      RepairPayment,
      $$RepairPaymentsTableFilterComposer,
      $$RepairPaymentsTableOrderingComposer,
      $$RepairPaymentsTableAnnotationComposer,
      $$RepairPaymentsTableCreateCompanionBuilder,
      $$RepairPaymentsTableUpdateCompanionBuilder,
      (RepairPayment, $$RepairPaymentsTableReferences),
      RepairPayment,
      PrefetchHooks Function({bool operationId, bool repairId})
    >;
typedef $$RepairEventsTableCreateCompanionBuilder =
    RepairEventsCompanion Function({
      Value<int> id,
      required String repairId,
      required RepairEvent event,
      required int at,
      required String userId,
      Value<int?> cost,
    });
typedef $$RepairEventsTableUpdateCompanionBuilder =
    RepairEventsCompanion Function({
      Value<int> id,
      Value<String> repairId,
      Value<RepairEvent> event,
      Value<int> at,
      Value<String> userId,
      Value<int?> cost,
    });

final class $$RepairEventsTableReferences
    extends
        BaseReferences<_$FonkhanaDatabase, $RepairEventsTable, RepairEventRow> {
  $$RepairEventsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $RepairsTable _repairIdTable(_$FonkhanaDatabase db) =>
      db.repairs.createAlias('repair_events__repair_id__repairs__id');

  $$RepairsTableProcessedTableManager get repairId {
    final $_column = $_itemColumn<String>('repair_id')!;

    final manager = $$RepairsTableTableManager(
      $_db,
      $_db.repairs,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_repairIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $UsersTable _userIdTable(_$FonkhanaDatabase db) =>
      db.users.createAlias('repair_events__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RepairEventsTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $RepairEventsTable> {
  $$RepairEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<RepairEvent, RepairEvent, String> get event =>
      $composableBuilder(
        column: $table.event,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnFilters(column),
  );

  $$RepairsTableFilterComposer get repairId {
    final $$RepairsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repairId,
      referencedTable: $db.repairs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairsTableFilterComposer(
            $db: $db,
            $table: $db.repairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepairEventsTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $RepairEventsTable> {
  $$RepairEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get event => $composableBuilder(
    column: $table.event,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get cost => $composableBuilder(
    column: $table.cost,
    builder: (column) => ColumnOrderings(column),
  );

  $$RepairsTableOrderingComposer get repairId {
    final $$RepairsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repairId,
      referencedTable: $db.repairs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairsTableOrderingComposer(
            $db: $db,
            $table: $db.repairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepairEventsTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $RepairEventsTable> {
  $$RepairEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<RepairEvent, String> get event =>
      $composableBuilder(column: $table.event, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<int> get cost =>
      $composableBuilder(column: $table.cost, builder: (column) => column);

  $$RepairsTableAnnotationComposer get repairId {
    final $$RepairsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.repairId,
      referencedTable: $db.repairs,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RepairsTableAnnotationComposer(
            $db: $db,
            $table: $db.repairs,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RepairEventsTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $RepairEventsTable,
          RepairEventRow,
          $$RepairEventsTableFilterComposer,
          $$RepairEventsTableOrderingComposer,
          $$RepairEventsTableAnnotationComposer,
          $$RepairEventsTableCreateCompanionBuilder,
          $$RepairEventsTableUpdateCompanionBuilder,
          (RepairEventRow, $$RepairEventsTableReferences),
          RepairEventRow,
          PrefetchHooks Function({bool repairId, bool userId})
        > {
  $$RepairEventsTableTableManager(
    _$FonkhanaDatabase db,
    $RepairEventsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RepairEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RepairEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RepairEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> repairId = const Value.absent(),
                Value<RepairEvent> event = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<int?> cost = const Value.absent(),
              }) => RepairEventsCompanion(
                id: id,
                repairId: repairId,
                event: event,
                at: at,
                userId: userId,
                cost: cost,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String repairId,
                required RepairEvent event,
                required int at,
                required String userId,
                Value<int?> cost = const Value.absent(),
              }) => RepairEventsCompanion.insert(
                id: id,
                repairId: repairId,
                event: event,
                at: at,
                userId: userId,
                cost: cost,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RepairEventsTable, RepairEventRow>(table),
                  $$RepairEventsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({repairId = false, userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (repairId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.repairId,
                        referencedTable: $$RepairEventsTableReferences
                            ._repairIdTable(db),
                        referencedColumn: $$RepairEventsTableReferences
                            ._repairIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (userId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.userId,
                        referencedTable: $$RepairEventsTableReferences
                            ._userIdTable(db),
                        referencedColumn: $$RepairEventsTableReferences
                            ._userIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RepairEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $RepairEventsTable,
      RepairEventRow,
      $$RepairEventsTableFilterComposer,
      $$RepairEventsTableOrderingComposer,
      $$RepairEventsTableAnnotationComposer,
      $$RepairEventsTableCreateCompanionBuilder,
      $$RepairEventsTableUpdateCompanionBuilder,
      (RepairEventRow, $$RepairEventsTableReferences),
      RepairEventRow,
      PrefetchHooks Function({bool repairId, bool userId})
    >;
typedef $$UserActionsTableCreateCompanionBuilder =
    UserActionsCompanion Function({
      Value<int> id,
      required String userId,
      required int at,
      required UserAction action,
      required String subject,
    });
typedef $$UserActionsTableUpdateCompanionBuilder =
    UserActionsCompanion Function({
      Value<int> id,
      Value<String> userId,
      Value<int> at,
      Value<UserAction> action,
      Value<String> subject,
    });

final class $$UserActionsTableReferences
    extends
        BaseReferences<_$FonkhanaDatabase, $UserActionsTable, UserActionRow> {
  $$UserActionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$FonkhanaDatabase db) =>
      db.users.createAlias('user_actions__user_id__users__id');

  $$UsersTableProcessedTableManager get userId {
    final $_column = $_itemColumn<String>('user_id')!;

    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$UserActionsTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $UserActionsTable> {
  $$UserActionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<UserAction, UserAction, String> get action =>
      $composableBuilder(
        column: $table.action,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserActionsTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $UserActionsTable> {
  $$UserActionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get action => $composableBuilder(
    column: $table.action,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get subject => $composableBuilder(
    column: $table.subject,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserActionsTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $UserActionsTable> {
  $$UserActionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumnWithTypeConverter<UserAction, String> get action =>
      $composableBuilder(column: $table.action, builder: (column) => column);

  GeneratedColumn<String> get subject =>
      $composableBuilder(column: $table.subject, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$UserActionsTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $UserActionsTable,
          UserActionRow,
          $$UserActionsTableFilterComposer,
          $$UserActionsTableOrderingComposer,
          $$UserActionsTableAnnotationComposer,
          $$UserActionsTableCreateCompanionBuilder,
          $$UserActionsTableUpdateCompanionBuilder,
          (UserActionRow, $$UserActionsTableReferences),
          UserActionRow,
          PrefetchHooks Function({bool userId})
        > {
  $$UserActionsTableTableManager(_$FonkhanaDatabase db, $UserActionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$UserActionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$UserActionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$UserActionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<UserAction> action = const Value.absent(),
                Value<String> subject = const Value.absent(),
              }) => UserActionsCompanion(
                id: id,
                userId: userId,
                at: at,
                action: action,
                subject: subject,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String userId,
                required int at,
                required UserAction action,
                required String subject,
              }) => UserActionsCompanion.insert(
                id: id,
                userId: userId,
                at: at,
                action: action,
                subject: subject,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$UserActionsTable, UserActionRow>(table),
                  $$UserActionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (userId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.userId,
                        referencedTable: $$UserActionsTableReferences
                            ._userIdTable(db),
                        referencedColumn: $$UserActionsTableReferences
                            ._userIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$UserActionsTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $UserActionsTable,
      UserActionRow,
      $$UserActionsTableFilterComposer,
      $$UserActionsTableOrderingComposer,
      $$UserActionsTableAnnotationComposer,
      $$UserActionsTableCreateCompanionBuilder,
      $$UserActionsTableUpdateCompanionBuilder,
      (UserActionRow, $$UserActionsTableReferences),
      UserActionRow,
      PrefetchHooks Function({bool userId})
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String name,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> name,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (
            Setting,
            BaseReferences<_$FonkhanaDatabase, $SettingsTable, Setting>,
          ),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$FonkhanaDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> name = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(name: name, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String name,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                name: name,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$FonkhanaDatabase, $SettingsTable, Setting>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$FonkhanaDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$PhonesTableCreateCompanionBuilder = PhonesCompanion Function({
  required String id,
  required String name,
  required String secretHash,
  Value<String?> userId,
  Value<bool> owner,
  required int pairedAt,
  required int seenAt,
  Value<int> rowid,
});
typedef $$PhonesTableUpdateCompanionBuilder = PhonesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String> secretHash,
  Value<String?> userId,
  Value<bool> owner,
  Value<int> pairedAt,
  Value<int> seenAt,
  Value<int> rowid,
});

final class $$PhonesTableReferences
    extends BaseReferences<_$FonkhanaDatabase, $PhonesTable, Phone> {
  $$PhonesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $UsersTable _userIdTable(_$FonkhanaDatabase db) =>
      db.users.createAlias('phones__user_id__users__id');

  $$UsersTableProcessedTableManager? get userId {
    final $_column = $_itemColumn<String>('user_id');
    if ($_column == null) return null;
    final manager = $$UsersTableTableManager(
      $_db,
      $_db.users,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_userIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PhonesTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $PhonesTable> {
  $$PhonesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secretHash => $composableBuilder(
    column: $table.secretHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pairedAt => $composableBuilder(
    column: $table.pairedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get seenAt => $composableBuilder(
    column: $table.seenAt,
    builder: (column) => ColumnFilters(column),
  );

  $$UsersTableFilterComposer get userId {
    final $$UsersTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableFilterComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhonesTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $PhonesTable> {
  $$PhonesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secretHash => $composableBuilder(
    column: $table.secretHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get owner => $composableBuilder(
    column: $table.owner,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pairedAt => $composableBuilder(
    column: $table.pairedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get seenAt => $composableBuilder(
    column: $table.seenAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$UsersTableOrderingComposer get userId {
    final $$UsersTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableOrderingComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhonesTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $PhonesTable> {
  $$PhonesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get secretHash => $composableBuilder(
    column: $table.secretHash,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get owner =>
      $composableBuilder(column: $table.owner, builder: (column) => column);

  GeneratedColumn<int> get pairedAt =>
      $composableBuilder(column: $table.pairedAt, builder: (column) => column);

  GeneratedColumn<int> get seenAt =>
      $composableBuilder(column: $table.seenAt, builder: (column) => column);

  $$UsersTableAnnotationComposer get userId {
    final $$UsersTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.userId,
      referencedTable: $db.users,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$UsersTableAnnotationComposer(
            $db: $db,
            $table: $db.users,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PhonesTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $PhonesTable,
          Phone,
          $$PhonesTableFilterComposer,
          $$PhonesTableOrderingComposer,
          $$PhonesTableAnnotationComposer,
          $$PhonesTableCreateCompanionBuilder,
          $$PhonesTableUpdateCompanionBuilder,
          (Phone, $$PhonesTableReferences),
          Phone,
          PrefetchHooks Function({bool userId})
        > {
  $$PhonesTableTableManager(_$FonkhanaDatabase db, $PhonesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhonesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhonesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhonesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> secretHash = const Value.absent(),
                Value<String?> userId = const Value.absent(),
                Value<bool> owner = const Value.absent(),
                Value<int> pairedAt = const Value.absent(),
                Value<int> seenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhonesCompanion(
                id: id,
                name: name,
                secretHash: secretHash,
                userId: userId,
                owner: owner,
                pairedAt: pairedAt,
                seenAt: seenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required String secretHash,
                Value<String?> userId = const Value.absent(),
                Value<bool> owner = const Value.absent(),
                required int pairedAt,
                required int seenAt,
                Value<int> rowid = const Value.absent(),
              }) => PhonesCompanion.insert(
                id: id,
                name: name,
                secretHash: secretHash,
                userId: userId,
                owner: owner,
                pairedAt: pairedAt,
                seenAt: seenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhonesTable, Phone>(table),
                  $$PhonesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({userId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (userId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.userId,
                        referencedTable: $$PhonesTableReferences._userIdTable(
                          db,
                        ),
                        referencedColumn: $$PhonesTableReferences
                            ._userIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$PhonesTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $PhonesTable,
      Phone,
      $$PhonesTableFilterComposer,
      $$PhonesTableOrderingComposer,
      $$PhonesTableAnnotationComposer,
      $$PhonesTableCreateCompanionBuilder,
      $$PhonesTableUpdateCompanionBuilder,
      (Phone, $$PhonesTableReferences),
      Phone,
      PrefetchHooks Function({bool userId})
    >;
typedef $$PhoneRequestsTableCreateCompanionBuilder =
    PhoneRequestsCompanion Function({
      required String id,
      required String phoneId,
      required int at,
      required String answer,
      Value<int> rowid,
    });
typedef $$PhoneRequestsTableUpdateCompanionBuilder =
    PhoneRequestsCompanion Function({
      Value<String> id,
      Value<String> phoneId,
      Value<int> at,
      Value<String> answer,
      Value<int> rowid,
    });

class $$PhoneRequestsTableFilterComposer
    extends Composer<_$FonkhanaDatabase, $PhoneRequestsTable> {
  $$PhoneRequestsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phoneId => $composableBuilder(
    column: $table.phoneId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnFilters(column),
  );
}

class $$PhoneRequestsTableOrderingComposer
    extends Composer<_$FonkhanaDatabase, $PhoneRequestsTable> {
  $$PhoneRequestsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phoneId => $composableBuilder(
    column: $table.phoneId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get at => $composableBuilder(
    column: $table.at,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get answer => $composableBuilder(
    column: $table.answer,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PhoneRequestsTableAnnotationComposer
    extends Composer<_$FonkhanaDatabase, $PhoneRequestsTable> {
  $$PhoneRequestsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get phoneId =>
      $composableBuilder(column: $table.phoneId, builder: (column) => column);

  GeneratedColumn<int> get at =>
      $composableBuilder(column: $table.at, builder: (column) => column);

  GeneratedColumn<String> get answer =>
      $composableBuilder(column: $table.answer, builder: (column) => column);
}

class $$PhoneRequestsTableTableManager
    extends
        RootTableManager<
          _$FonkhanaDatabase,
          $PhoneRequestsTable,
          PhoneRequest,
          $$PhoneRequestsTableFilterComposer,
          $$PhoneRequestsTableOrderingComposer,
          $$PhoneRequestsTableAnnotationComposer,
          $$PhoneRequestsTableCreateCompanionBuilder,
          $$PhoneRequestsTableUpdateCompanionBuilder,
          (
            PhoneRequest,
            BaseReferences<
              _$FonkhanaDatabase,
              $PhoneRequestsTable,
              PhoneRequest
            >,
          ),
          PhoneRequest,
          PrefetchHooks Function()
        > {
  $$PhoneRequestsTableTableManager(
    _$FonkhanaDatabase db,
    $PhoneRequestsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PhoneRequestsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PhoneRequestsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PhoneRequestsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> phoneId = const Value.absent(),
                Value<int> at = const Value.absent(),
                Value<String> answer = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => PhoneRequestsCompanion(
                id: id,
                phoneId: phoneId,
                at: at,
                answer: answer,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String phoneId,
                required int at,
                required String answer,
                Value<int> rowid = const Value.absent(),
              }) => PhoneRequestsCompanion.insert(
                id: id,
                phoneId: phoneId,
                at: at,
                answer: answer,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PhoneRequestsTable, PhoneRequest>(table),
                  BaseReferences<
                    _$FonkhanaDatabase,
                    $PhoneRequestsTable,
                    PhoneRequest
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$PhoneRequestsTableProcessedTableManager =
    ProcessedTableManager<
      _$FonkhanaDatabase,
      $PhoneRequestsTable,
      PhoneRequest,
      $$PhoneRequestsTableFilterComposer,
      $$PhoneRequestsTableOrderingComposer,
      $$PhoneRequestsTableAnnotationComposer,
      $$PhoneRequestsTableCreateCompanionBuilder,
      $$PhoneRequestsTableUpdateCompanionBuilder,
      (
        PhoneRequest,
        BaseReferences<_$FonkhanaDatabase, $PhoneRequestsTable, PhoneRequest>,
      ),
      PhoneRequest,
      PrefetchHooks Function()
    >;

class $FonkhanaDatabaseManager {
  final _$FonkhanaDatabase _db;
  $FonkhanaDatabaseManager(this._db);
  $$UsersTableTableManager get users =>
      $$UsersTableTableManager(_db, _db.users);
  $$UserPermissionsTableTableManager get userPermissions =>
      $$UserPermissionsTableTableManager(_db, _db.userPermissions);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$CustomersTableTableManager get customers =>
      $$CustomersTableTableManager(_db, _db.customers);
  $$MoneyOperationsTableTableManager get moneyOperations =>
      $$MoneyOperationsTableTableManager(_db, _db.moneyOperations);
  $$MoneyEntriesTableTableManager get moneyEntries =>
      $$MoneyEntriesTableTableManager(_db, _db.moneyEntries);
  $$DayClosingsTableTableManager get dayClosings =>
      $$DayClosingsTableTableManager(_db, _db.dayClosings);
  $$DayClosingLinesTableTableManager get dayClosingLines =>
      $$DayClosingLinesTableTableManager(_db, _db.dayClosingLines);
  $$ProductsTableTableManager get products =>
      $$ProductsTableTableManager(_db, _db.products);
  $$ProductPiecesTableTableManager get productPieces =>
      $$ProductPiecesTableTableManager(_db, _db.productPieces);
  $$StockMovementsTableTableManager get stockMovements =>
      $$StockMovementsTableTableManager(_db, _db.stockMovements);
  $$SalesTableTableManager get sales =>
      $$SalesTableTableManager(_db, _db.sales);
  $$SaleItemsTableTableManager get saleItems =>
      $$SaleItemsTableTableManager(_db, _db.saleItems);
  $$RepairsTableTableManager get repairs =>
      $$RepairsTableTableManager(_db, _db.repairs);
  $$RepairPaymentsTableTableManager get repairPayments =>
      $$RepairPaymentsTableTableManager(_db, _db.repairPayments);
  $$RepairEventsTableTableManager get repairEvents =>
      $$RepairEventsTableTableManager(_db, _db.repairEvents);
  $$UserActionsTableTableManager get userActions =>
      $$UserActionsTableTableManager(_db, _db.userActions);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$PhonesTableTableManager get phones =>
      $$PhonesTableTableManager(_db, _db.phones);
  $$PhoneRequestsTableTableManager get phoneRequests =>
      $$PhoneRequestsTableTableManager(_db, _db.phoneRequests);
}
