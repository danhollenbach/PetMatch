import { createContext, useContext, useState, type ReactNode } from "react"

type SessionValue = {
  /** CNPJ do abrigo gerenciado; null = visitante público. */
  cnpj: string | null
  setCnpj: (cnpj: string | null) => void
}

const SessionContext = createContext<SessionValue | null>(null)

export function SessionProvider({ children }: { children: ReactNode }) {
  const [cnpj, setCnpj] = useState<string | null>(null)
  return <SessionContext.Provider value={{ cnpj, setCnpj }}>{children}</SessionContext.Provider>
}

export function useSession() {
  const ctx = useContext(SessionContext)
  if (!ctx) throw new Error("useSession deve ser usado dentro de <SessionProvider>")
  return ctx
}
