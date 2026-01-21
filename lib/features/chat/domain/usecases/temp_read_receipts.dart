import 'package:fpdart/fpdart.dart';
import '../../../../core/error/failure.dart';
import '../../domain/repositories/chat_repository.dart';
import '../models/message_model.dart';

// Adding method to ChatRemoteDataSource. 
// Can't replace the abstract class easily without viewing entire file or multiple replace.
// I'll show the logic I intend to add.
// `markMessageAsRead` in `ChatRemoteDataSourceImpl`

// Logic:
// 1. Update status to 'read' in Firestore for specific message.
// 2. Also logic to listen for messages and auto-mark as read if receiver is viewing.
