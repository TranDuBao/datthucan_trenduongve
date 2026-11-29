import { Router } from 'express';
import { StoreChatController } from '../controllers/store_chat_controller';
import { ChatReportReasonController } from '../controllers/chat_report_reason_controller';
import { authMiddleware } from '../middlewares/auth_middleware';

const router = Router();
const controller = new StoreChatController();
const reasonController = new ChatReportReasonController();

router.use(authMiddleware as any);

router.get('/report-reasons', reasonController.getActiveReasons as any);
router.get('/conversations', controller.getMyConversations as any);
router.get('/unread-count', controller.getUnreadCount as any);
router.post('/conversations', controller.openConversation as any);
router.get('/conversations/:id/messages', controller.getMessages as any);
router.post('/conversations/:id/messages', controller.sendMessage as any);
router.patch('/conversations/:id/read', controller.markAsRead as any);

export default router;

