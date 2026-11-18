
import { axiosUtil, ResponseVO } from "@pdb/network"
import { PreferencesUtil } from "@pura/harmony-utils";

// @ObservedV2
// export class LoginUser{
//   @Trace phoneNumber:string = ""
//   // @Trace code:string=""
//   //demo后端登录接口,密码有页面输入框传入，后端用sha256(密码+手机号)校验
//   @Trace passWord:string = ''
// }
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
  college:string="";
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

