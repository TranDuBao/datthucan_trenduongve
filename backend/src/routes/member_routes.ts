import { Router } from 'express';
import { authMiddleware } from '../middlewares/auth_middleware';
import { MemberPointsController } from '../controllers/member_points_controller';

const router = Router();
const ctrl = new MemberPointsController();

// --- Admin routes ---
router.get('/stats', authMiddleware as any, ctrl.getStats);
router.get('/email-logs', authMiddleware as any, ctrl.getEmailLogs);
router.get('/template', authMiddleware as any, ctrl.getTemplate);
router.put('/template', authMiddleware as any, ctrl.updateTemplate);
router.post('/template/reset', authMiddleware as any, ctrl.resetTemplate);
router.get('/template/preview', authMiddleware as any, ctrl.previewTemplate);
router.get('/customers', authMiddleware as any, ctrl.getCustomers);
router.post('/backfill', authMiddleware as any, ctrl.backfill);

// --- Authenticated user route ---
router.get('/my-points', authMiddleware as any, ctrl.getMyPoints);

export default router;

