import { axiosUtil, ResponseVO } from "@pdb/network"
import { PreferencesUtil } from "@pura/harmony-utils";

export class LoginParam{
   phoneNumber:string = ""
   passWord:string = ''
   code?:string=''
}

export class UserInfo{
  id: number = 0;
  phoneNumber: string = "";
  avatar: string = "";
  nickName: string = "";
  status:number=1;
}
//注册
export async function regUser(u:LoginParam):Promise<ResponseVO<string>>{
  return axiosUtil.post<string>("/users/reg",u)
}
export async function login(u:LoginParam):Promise<ResponseVO<string>>{
  return axiosUtil.post<string>("/login",u).then((res:ResponseVO<string>)=>{
    if(res.code == 200){
      PreferencesUtil.putSync("token",res.data)
    }
    return res
  })
}
export async function getUserInfo():Promise<ResponseVO<UserInfo>>{
  //用户信息获取需要携带token
  return axiosUtil.get<UserInfo>("/users/user-info").then((res:ResponseVO<UserInfo>)=>{
    if(res.code == 200){
      PreferencesUtil.putSync("userInfo",res.data)
    }
    return res
  })
}

