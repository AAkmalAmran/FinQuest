const jwt = require('jsonwebtoken');

const UNAUTHORIZED_MESSAGE =
  'Sesi tidak valid atau telah berakhir. Silakan masuk kembali.';

function authenticate(req, res, next) {
  const authHeader = req.headers.authorization;
  if (typeof authHeader !== 'string' || !authHeader.startsWith('Bearer ')) {
    return res.status(401).json({ message: UNAUTHORIZED_MESSAGE });
  }

  const token = authHeader.slice('Bearer '.length).trim();
  if (!token) {
    return res.status(401).json({ message: UNAUTHORIZED_MESSAGE });
  }

  const secret = process.env.JWT_SECRET;
  if (!secret) {
    return next(new Error('Missing JWT_SECRET environment variable'));
  }

  try {
    const decoded = jwt.verify(token, secret, { algorithms: ['HS256'] });
    const userId = Number(decoded.sub);
    if (!Number.isInteger(userId) || userId <= 0) {
      return res.status(401).json({ message: UNAUTHORIZED_MESSAGE });
    }

    req.user = {
      id: userId,
      email: typeof decoded.email === 'string' ? decoded.email : '',
    };
    return next();
  } catch (_err) {
    return res.status(401).json({ message: UNAUTHORIZED_MESSAGE });
  }
}

module.exports = {
  authenticate,
};
