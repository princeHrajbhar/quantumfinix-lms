// Cookie names for the login tokens. Shiksha Nation CRM uses its own names: cookies are not
// separated by port, so with the shared names the CRM (localhost:5174) and Vacademy
// (localhost:5173) would overwrite each other's login.
export enum TokenKey {
    accessToken = 'crm_accessToken',
    refreshToken = 'crm_refreshToken',
}

export interface Tokens {
    accessToken: string;
    refreshToken: string;
}

export interface Role {
    name: string;
    createdTime: string;
    displayName: string;
    description?: string;
    users: string[];
    groups: string[];
    roles: string[];
    domains: string[];
    isEnabled: boolean;
}

export interface Authority {
    permissions: string[];
    roles: string[];
}

export interface IAccessToken {
    fullname: string;
    user: string;
    email: string;
    is_root_user: boolean;
    authorities: Record<string, Authority>;
    username: string;
    sub: string;
    iat: number;
    exp: number;
}
