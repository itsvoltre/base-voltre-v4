import React from 'react';

interface AuthGateProps {
  children: React.ReactNode;
}

// Vérification de licence désactivée (usage personnel, base non revendue)
const AuthGate: React.FC<AuthGateProps> = ({ children }) => {
  return <>{children}</>;
};

export default AuthGate;
